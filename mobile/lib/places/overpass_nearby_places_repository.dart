import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:http/http.dart' as http;

import '../config/worldlens_config.dart';
import '../data/verified_venues.dart';
import '../models/nearby_place.dart';
import '../repositories/venue_repository.dart';
import 'geo_math.dart';
import 'nearby_places_repository.dart';

/// OpenStreetMap Overpass API implementation of [NearbyPlacesRepository].
///
/// Queries nodes, ways, and relations (`nwr`) around the user's real position
/// with `out center tags;` so ways and relations provide lightweight center
/// coordinates without full geometry bloat.
///
/// Enforces descriptive `User-Agent` identification, response caching,
/// concurrent-request coalescing, and cooldowns to respect public Overpass API
/// usage policies.
class OverpassNearbyPlacesRepository implements VenueRepository {
  OverpassNearbyPlacesRepository({
    http.Client? client,
    Uri? endpoint,
    List<Uri>? endpoints,
    this.userAgent = WorldLensConfig.appUserAgent,
    this.requestTimeout = const Duration(seconds: 12),
    this.cacheTtl = const Duration(minutes: 5),
    this.cacheDistanceMeters = 150,
    this.minRefreshCooldown = const Duration(seconds: 3),
    this.rateLimitCooldown = const Duration(seconds: 30),
    this.venueCatalog = const VerifiedVenueCatalog(),
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _endpoints = _resolveEndpoints(endpoint, endpoints),
       _clock = clock ?? DateTime.now;

  static const String defaultEndpoint = WorldLensConfig.overpassEndpoint;

  static List<Uri> _resolveEndpoints(Uri? endpoint, List<Uri>? endpoints) {
    if (endpoints != null && endpoints.isNotEmpty) {
      return List.unmodifiable(endpoints);
    }
    if (endpoint != null) {
      return List.unmodifiable([endpoint]);
    }
    return List.unmodifiable([
      Uri.parse(WorldLensConfig.overpassEndpoint),
      for (final fallback in WorldLensConfig.overpassFallbackEndpoints)
        if (fallback != WorldLensConfig.overpassEndpoint) Uri.parse(fallback),
    ]);
  }

  final http.Client _client;
  final bool _ownsClient;
  final List<Uri> _endpoints;
  final String userAgent;
  final Duration requestTimeout;
  final Duration cacheTtl;
  final double cacheDistanceMeters;
  final Duration minRefreshCooldown;
  final Duration rateLimitCooldown;
  final VerifiedVenueCatalog venueCatalog;
  final DateTime Function() _clock;

  _CachedSnapshot? _cache;
  DateTime? _lastNetworkAttemptAt;
  DateTime? _rateLimitedUntil;
  Future<NearbyPlacesResult>? _inFlightRequest;
  _RequestKey? _inFlightKey;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Invalid coordinates provided for nearby search.',
      );
    }

    final safeRadius = radiusMeters.clamp(100, 50000);
    final now = _clock();

    // Serve valid cache when within spatial + temporal thresholds.
    if (!forceRefresh && _cache != null && _cache!.radiusMeters == safeRadius) {
      final age = now.difference(_cache!.fetchedAt);
      final moved = GeoMath.distanceMeters(
        _cache!.latitude,
        _cache!.longitude,
        latitude,
        longitude,
      );
      if (age < cacheTtl && moved < cacheDistanceMeters) {
        final reprojected = _reprojectAndSort(
          _cache!.places,
          latitude: latitude,
          longitude: longitude,
          maxRadiusMeters: safeRadius,
        );
        return NearbyPlacesResult(
          places: reprojected,
          fetchedAt: _cache!.fetchedAt,
          radiusMeters: safeRadius,
          fromCache: true,
        );
      }
    }

    // Coalesce concurrent requests for the same radius within cache distance
    // (handles minor GPS jitter between Home and Explore mounting together).
    final key = _RequestKey(latitude, longitude, safeRadius);
    if (_inFlightRequest != null && _inFlightKey != null) {
      final sameRadius = _inFlightKey!.radius == safeRadius;
      final closeEnough =
          GeoMath.distanceMeters(
            _inFlightKey!.lat,
            _inFlightKey!.lng,
            latitude,
            longitude,
          ) <
          cacheDistanceMeters;
      if (sameRadius && closeEnough) {
        _debugLog(
          'Coalescing concurrent Overpass request (radius=${safeRadius}m)',
        );
        return _inFlightRequest!;
      }
    }

    // Honor rate-limit backoff window.
    if (_rateLimitedUntil != null && now.isBefore(_rateLimitedUntil!)) {
      if (_cache != null && _cache!.radiusMeters == safeRadius) {
        return NearbyPlacesResult(
          places: _reprojectAndSort(
            _cache!.places,
            latitude: latitude,
            longitude: longitude,
            maxRadiusMeters: safeRadius,
          ),
          fetchedAt: _cache!.fetchedAt,
          radiusMeters: safeRadius,
          fromCache: true,
        );
      }
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.rateLimited,
        message:
            'Nearby places service is busy. Please wait a moment and retry.',
      );
    }

    // Prevent rapid consecutive refreshes from hammering the public endpoint.
    if (forceRefresh &&
        _lastNetworkAttemptAt != null &&
        now.difference(_lastNetworkAttemptAt!) < minRefreshCooldown &&
        _cache != null &&
        _cache!.radiusMeters == safeRadius) {
      return NearbyPlacesResult(
        places: _reprojectAndSort(
          _cache!.places,
          latitude: latitude,
          longitude: longitude,
          maxRadiusMeters: safeRadius,
        ),
        fetchedAt: _cache!.fetchedAt,
        radiusMeters: safeRadius,
        fromCache: true,
      );
    }

    final future = _performFetch(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: safeRadius,
    );
    _inFlightRequest = future;
    _inFlightKey = key;

    try {
      return await future;
    } finally {
      if (identical(_inFlightRequest, future)) {
        _inFlightRequest = null;
        _inFlightKey = null;
      }
    }
  }

  Future<NearbyPlacesResult> _performFetch({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) async {
    _lastNetworkAttemptAt = _clock();
    final query = buildOverpassQuery(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );

    NearbyPlacesException? lastError;

    for (var i = 0; i < _endpoints.length; i++) {
      final endpoint = _endpoints[i];
      final sw = Stopwatch()..start();
      _debugLog(
        'Overpass attempt ${i + 1}/${_endpoints.length}: '
        'host=${endpoint.host} radius=${radiusMeters}m timeout=${requestTimeout.inSeconds}s',
      );

      final http.Response response;
      try {
        response = await _client
            .post(
              endpoint,
              headers: <String, String>{
                'Content-Type':
                    'application/x-www-form-urlencoded; charset=UTF-8',
                'Accept': 'application/json',
                'User-Agent': userAgent,
              },
              body: <String, String>{'data': query},
            )
            .timeout(requestTimeout);
      } on TimeoutException {
        sw.stop();
        _debugLog(
          'Overpass timeout: host=${endpoint.host} elapsed=${sw.elapsedMilliseconds}ms',
        );
        lastError = const NearbyPlacesException(
          type: NearbyPlacesFailureType.timeout,
          message: 'Request timed out while loading nearby places. Tap Retry.',
        );
        continue;
      } on SocketException catch (e) {
        sw.stop();
        _debugLog(
          'Overpass socket error: host=${endpoint.host} elapsed=${sw.elapsedMilliseconds}ms (${e.runtimeType})',
        );
        lastError = const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message:
              'No internet connection. Connect to the network and tap Retry.',
        );
        continue;
      } on http.ClientException {
        sw.stop();
        _debugLog(
          'Overpass client error: host=${endpoint.host} elapsed=${sw.elapsedMilliseconds}ms',
        );
        lastError = const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message: 'Unable to reach OpenStreetMap right now. Check connection and retry.',
        );
        continue;
      }

      sw.stop();
      _debugLog(
        'Overpass response: host=${endpoint.host} status=${response.statusCode} '
        'elapsed=${sw.elapsedMilliseconds}ms bytes=${response.bodyBytes.length}',
      );

      if (response.statusCode == 429) {
        lastError = const NearbyPlacesException(
          type: NearbyPlacesFailureType.rateLimited,
          message: 'OpenStreetMap rate limit reached. Please retry shortly.',
        );
        continue;
      }

      if (response.statusCode == 504) {
        lastError = const NearbyPlacesException(
          type: NearbyPlacesFailureType.timeout,
          message: 'Nearby places server timed out. Please tap Retry.',
        );
        continue;
      }

      if (response.statusCode != 200) {
        lastError = NearbyPlacesException(
          type: NearbyPlacesFailureType.serverError,
          message:
              'Nearby places service returned HTTP ${response.statusCode}.',
        );
        continue;
      }

      final List<NearbyPlace> parsedPlaces;
      try {
        parsedPlaces = parseOverpassResponse(
          response.body,
          userLatitude: latitude,
          userLongitude: longitude,
          maxRadiusMeters: radiusMeters,
        );
      } on NearbyPlacesException catch (e) {
        _debugLog('Overpass parse error: host=${endpoint.host} type=${e.type}');
        _logMalformedBodyDiagnostic(endpoint: endpoint, response: response);
        lastError = e;
        continue;
      }

      final mergedPlaces = venueCatalog.mergeIntoPlaces(
        parsedPlaces,
        userLatitude: latitude,
        userLongitude: longitude,
        maxRadiusMeters: radiusMeters,
      );

      _debugLog(
        'Overpass success: host=${endpoint.host} parsed=${parsedPlaces.length} '
        'merged=${mergedPlaces.length}',
      );

      final fetchedAt = _clock();
      _rateLimitedUntil = null;
      _cache = _CachedSnapshot(
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
        fetchedAt: fetchedAt,
        places: mergedPlaces,
      );

      return NearbyPlacesResult(
        places: mergedPlaces,
        fetchedAt: fetchedAt,
        radiusMeters: radiusMeters,
        fromCache: false,
      );
    }

    if (lastError?.type == NearbyPlacesFailureType.rateLimited) {
      _rateLimitedUntil = _clock().add(rateLimitCooldown);
    }

    final cached = _cache;
    if (cached != null &&
        cached.radiusMeters == radiusMeters &&
        GeoMath.distanceMeters(
              cached.latitude,
              cached.longitude,
              latitude,
              longitude,
            ) <
            cacheDistanceMeters) {
      return NearbyPlacesResult(
        places: _reprojectAndSort(
          cached.places,
          latitude: latitude,
          longitude: longitude,
          maxRadiusMeters: radiusMeters,
        ),
        fetchedAt: cached.fetchedAt,
        radiusMeters: radiusMeters,
        fromCache: true,
      );
    }

    throw lastError ??
        const NearbyPlacesException(
          type: NearbyPlacesFailureType.serverError,
          message: 'Unable to load nearby places right now. Tap Retry.',
        );
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[WorldLens/Overpass] $message');
    }
  }

  /// Temporary debug-only diagnostic for failed HTTP 200 Overpass payloads.
  /// Never logs raw user GPS coordinates or query bodies.
  void _logMalformedBodyDiagnostic({
    required Uri endpoint,
    required http.Response response,
  }) {
    if (!kDebugMode) return;
    final contentType = response.headers['content-type'] ?? 'unknown';
    final body = response.body;
    final preview = _redactForDebugLog(
      body.length > 500 ? body.substring(0, 500) : body,
    );

    _debugLog(
      'Diagnostic host=${endpoint.host} contentType="$contentType" '
      'bytes=${response.bodyBytes.length}',
    );
    _debugLog('Diagnostic bodyPreview(redacted)="$preview"');

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final keys = decoded.keys.toList(growable: false);
        final hasElements = decoded.containsKey('elements');
        final elementsType = hasElements
            ? decoded['elements'].runtimeType.toString()
            : 'absent';
        _debugLog(
          'Diagnostic jsonKeys=$keys hasElements=$hasElements '
          'elementsType=$elementsType',
        );
        final remark = decoded['remark'];
        if (remark is String && remark.isNotEmpty) {
          _debugLog(
            'Diagnostic remark(redacted)="${_redactForDebugLog(remark)}"',
          );
        }
        final error = decoded['error'];
        if (error != null) {
          _debugLog(
            'Diagnostic error(redacted)="${_redactForDebugLog(error.toString())}"',
          );
        }
      } else {
        _debugLog('Diagnostic jsonTopLevelType=${decoded.runtimeType}');
      }
    } on FormatException {
      _debugLog('Diagnostic jsonDecode=FormatException (non-JSON payload)');
    }
  }

  static String _redactForDebugLog(String input) {
    var result = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    result = result.replaceAll(
      RegExp(r'around\s*:\s*[^)]*', caseSensitive: false),
      'around:[REDACTED]',
    );
    result = result.replaceAll(
      RegExp(r'data\s*=\s*[^&\s"]*', caseSensitive: false),
      'data=[REDACTED]',
    );
    // Redact decimal numbers with >= 3 fractional digits to avoid leaking coords.
    result = result.replaceAll(RegExp(r'-?\d{1,3}\.\d{3,}'), '[NUM]');
    return result;
  }

  /// Builds an Overpass QL union query covering cafes, restaurants, shopping,
  /// convenience stores, malls, cinemas, entertainment, parks, attractions,
  /// and nearby cultural/civic venues.
  static String buildOverpassQuery({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) {
    final lat = latitude.toStringAsFixed(6);
    final lng = longitude.toStringAsFixed(6);
    return '''
[out:json][timeout:10];
(
  nwr["amenity"~"^(cafe|restaurant|fast_food|bar|pub|ice_cream|bakery|cinema|theatre|arts_centre|nightclub|marketplace|community_centre|college|university|school)\$"](around:$radiusMeters,$lat,$lng);
  nwr["shop"](around:$radiusMeters,$lat,$lng);
  nwr["leisure"~"^(park|garden|playground|amusement_arcade|bowling_alley|escape_game|stadium|sports_centre)\$"](around:$radiusMeters,$lat,$lng);
  nwr["tourism"~"^(attraction|museum|gallery|viewpoint|theme_park|zoo|aquarium)\$"](around:$radiusMeters,$lat,$lng);
);
out center tags;
''';
  }

  /// Parses, validates, deduplicates, computes distance/bearing, and sorts
  /// Overpass JSON elements into [NearbyPlace] instances.
  static List<NearbyPlace> parseOverpassResponse(
    String rawBody, {
    required double userLatitude,
    required double userLongitude,
    int? maxRadiusMeters,
  }) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawBody);
    } on FormatException {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Received an invalid response from OpenStreetMap.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Unexpected response format from OpenStreetMap.',
      );
    }

    final remark = decoded['remark'];
    final error = decoded['error'];
    final rawElements = decoded['elements'];
    final hasElementsList = rawElements is List;
    final emptyOrMissingElements = !hasElementsList || rawElements.isEmpty;

    if (emptyOrMissingElements) {
      final serverMessage = remark is String && remark.isNotEmpty
          ? remark
          : (error is String && error.isNotEmpty ? error : null);
      if (serverMessage != null) {
        final lower = serverMessage.toLowerCase();
        if (lower.contains('timed out') || lower.contains('timeout')) {
          throw const NearbyPlacesException(
            type: NearbyPlacesFailureType.timeout,
            message: 'OpenStreetMap query timed out. Please retry.',
          );
        }
        if (lower.contains('rate_limited') ||
            lower.contains('too many requests') ||
            lower.contains('quota')) {
          throw const NearbyPlacesException(
            type: NearbyPlacesFailureType.rateLimited,
            message: 'OpenStreetMap query was rate-limited. Please retry.',
          );
        }
        if (lower.contains('runtime error') ||
            lower.contains('out of memory') ||
            lower.contains('error') ||
            lower.contains('unavailable')) {
          throw const NearbyPlacesException(
            type: NearbyPlacesFailureType.serverError,
            message: 'OpenStreetMap reported a server error. Please retry.',
          );
        }
        if (!hasElementsList) {
          throw const NearbyPlacesException(
            type: NearbyPlacesFailureType.serverError,
            message: 'OpenStreetMap returned an error response. Please retry.',
          );
        }
      }
    }

    if (rawElements is! List) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Missing elements in OpenStreetMap response.',
      );
    }

    final seenIds = <String>{};
    final parsed = <NearbyPlace>[];

    for (final entry in rawElements) {
      if (entry is! Map<String, dynamic>) continue;
      final place = _parseElement(
        entry,
        userLatitude: userLatitude,
        userLongitude: userLongitude,
      );
      if (place == null) continue;
      if (!seenIds.add(place.id)) continue;

      if (maxRadiusMeters != null && place.distanceMeters > maxRadiusMeters) {
        continue;
      }

      parsed.add(place);
    }

    final deduplicated = _deduplicateCoLocatedByName(parsed);
    deduplicated.sort((a, b) {
      final distCompare = a.distanceMeters.compareTo(b.distanceMeters);
      if (distCompare != 0) return distCompare;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return deduplicated;
  }

  static NearbyPlace? _parseElement(
    Map<String, dynamic> element, {
    required double userLatitude,
    required double userLongitude,
  }) {
    final type = element['type'];
    final id = element['id'];
    final tagsRaw = element['tags'];
    if (type is! String || id is! int || tagsRaw is! Map) {
      return null;
    }
    if (type != 'node' && type != 'way' && type != 'relation') {
      return null;
    }

    final tags = tagsRaw.map(
      (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
    );

    final name = _firstNonEmpty([tags['name'], tags['name:en'], tags['brand']]);
    if (name == null) {
      // Do not fabricate names for unnamed OSM nodes/ways.
      return null;
    }

    final coords = _extractCoordinates(element, type);
    if (coords == null) {
      // Never fabricate missing coordinates.
      return null;
    }

    final classification = classifyTags(tags);
    final distance = GeoMath.distanceMeters(
      userLatitude,
      userLongitude,
      coords.$1,
      coords.$2,
    );
    final bearing = GeoMath.bearingDegrees(
      userLatitude,
      userLongitude,
      coords.$1,
      coords.$2,
    );

    return NearbyPlace(
      id: 'osm:$type:$id',
      osmType: type,
      osmId: id,
      name: name,
      category: classification.$1,
      rawCategoryLabel: classification.$2,
      latitude: coords.$1,
      longitude: coords.$2,
      distanceMeters: distance,
      bearingDegrees: bearing,
      description: _nonEmpty(tags['description']),
      address: _buildAddress(tags),
      openingHours: _nonEmpty(tags['opening_hours']),
      cuisine: _formatTagValue(tags['cuisine']),
      website: _firstNonEmpty([tags['website'], tags['contact:website']]),
      phone: _firstNonEmpty([tags['phone'], tags['contact:phone']]),
      wheelchair: _nonEmpty(tags['wheelchair']),
    );
  }

  static (double, double)? _extractCoordinates(
    Map<String, dynamic> element,
    String type,
  ) {
    double? lat;
    double? lon;

    if (type == 'node') {
      lat = _toDouble(element['lat']);
      lon = _toDouble(element['lon']);
    } else {
      final center = element['center'];
      if (center is Map) {
        lat = _toDouble(center['lat']);
        lon = _toDouble(center['lon']);
      } else {
        lat = _toDouble(element['lat']);
        lon = _toDouble(element['lon']);
      }
    }

    if (lat == null || lon == null || !lat.isFinite || !lon.isFinite) {
      return null;
    }
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      return null;
    }
    return (lat, lon);
  }

  /// Classifies OSM tags into [NearbyPlaceCategory] + human-readable tag label.
  static (NearbyPlaceCategory, String) classifyTags(Map<String, String> tags) {
    final amenity = (tags['amenity'] ?? '').trim().toLowerCase();
    final shop = (tags['shop'] ?? '').trim().toLowerCase();
    final leisure = (tags['leisure'] ?? '').trim().toLowerCase();
    final tourism = (tags['tourism'] ?? '').trim().toLowerCase();

    if (amenity == 'cafe' || shop == 'coffee' || shop == 'tea') {
      return (NearbyPlaceCategory.cafe, 'Cafe');
    }

    if (amenity == 'restaurant' ||
        amenity == 'fast_food' ||
        amenity == 'ice_cream' ||
        amenity == 'bakery' ||
        shop == 'bakery') {
      return (
        NearbyPlaceCategory.restaurant,
        _humanizeTag(amenity.isNotEmpty ? amenity : shop),
      );
    }

    if (amenity == 'cinema') {
      return (NearbyPlaceCategory.cinema, 'Cinema');
    }

    if (amenity == 'bar' ||
        amenity == 'pub' ||
        amenity == 'theatre' ||
        amenity == 'arts_centre' ||
        amenity == 'nightclub' ||
        leisure == 'amusement_arcade' ||
        leisure == 'bowling_alley' ||
        leisure == 'escape_game' ||
        leisure == 'stadium' ||
        leisure == 'sports_centre') {
      return (
        NearbyPlaceCategory.entertainment,
        _humanizeTag(amenity.isNotEmpty ? amenity : leisure),
      );
    }

    if (shop == 'mall' ||
        shop == 'department_store' ||
        amenity == 'marketplace') {
      return (
        NearbyPlaceCategory.mall,
        _humanizeTag(shop.isNotEmpty ? shop : amenity),
      );
    }

    if (shop == 'convenience' || shop == 'supermarket' || shop == 'kiosk') {
      return (NearbyPlaceCategory.convenience, _humanizeTag(shop));
    }

    if (shop.isNotEmpty) {
      return (NearbyPlaceCategory.shopping, _humanizeTag(shop));
    }

    if (leisure == 'park' || leisure == 'garden' || leisure == 'playground') {
      return (NearbyPlaceCategory.park, _humanizeTag(leisure));
    }

    if (amenity == 'college' ||
        amenity == 'university' ||
        amenity == 'school') {
      return (NearbyPlaceCategory.education, _humanizeTag(amenity));
    }

    if (tourism == 'attraction' ||
        tourism == 'museum' ||
        tourism == 'gallery' ||
        tourism == 'viewpoint' ||
        tourism == 'theme_park' ||
        tourism == 'zoo' ||
        tourism == 'aquarium') {
      return (NearbyPlaceCategory.attraction, _humanizeTag(tourism));
    }

    final fallback =
        _firstNonEmpty([amenity, leisure, tourism, shop]) ?? 'Venue';
    return (NearbyPlaceCategory.other, _humanizeTag(fallback));
  }

  /// Removes duplicate OSM representations of the same physical place (e.g. a
  /// building `way` and an interior `node` sharing the same name within 50 m).
  static List<NearbyPlace> _deduplicateCoLocatedByName(
    List<NearbyPlace> places,
  ) {
    final result = <NearbyPlace>[];
    for (final candidate in places) {
      final normalized = _normalizeName(candidate.name);
      final existingIndex = result.indexWhere((existing) {
        if (_normalizeName(existing.name) != normalized) return false;
        final separation = GeoMath.distanceMeters(
          existing.latitude,
          existing.longitude,
          candidate.latitude,
          candidate.longitude,
        );
        return separation <= 50.0;
      });

      if (existingIndex < 0) {
        result.add(candidate);
      } else {
        final current = result[existingIndex];
        if (_metadataScore(candidate) > _metadataScore(current)) {
          result[existingIndex] = candidate;
        }
      }
    }
    return result;
  }

  static int _metadataScore(NearbyPlace place) {
    var score = 0;
    if (place.description != null) score++;
    if (place.address != null) score++;
    if (place.openingHours != null) score++;
    if (place.cuisine != null) score++;
    if (place.website != null) score++;
    if (place.phone != null) score++;
    if (place.osmType == 'node') score++;
    return score;
  }

  static List<NearbyPlace> _reprojectAndSort(
    List<NearbyPlace> cached, {
    required double latitude,
    required double longitude,
    required int maxRadiusMeters,
  }) {
    final updated = cached
        .map(
          (p) => p.copyWith(
            distanceMeters: GeoMath.distanceMeters(
              latitude,
              longitude,
              p.latitude,
              p.longitude,
            ),
            bearingDegrees: GeoMath.bearingDegrees(
              latitude,
              longitude,
              p.latitude,
              p.longitude,
            ),
          ),
        )
        .where((p) => p.distanceMeters <= maxRadiusMeters)
        .toList();
    updated.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return updated;
  }

  static String? _buildAddress(Map<String, String> tags) {
    final full = _nonEmpty(tags['addr:full']);
    if (full != null) return full;

    final house = _nonEmpty(tags['addr:housenumber']);
    final street = _nonEmpty(tags['addr:street']);
    final suburb = _nonEmpty(tags['addr:suburb']);
    final city = _nonEmpty(tags['addr:city']);

    final streetPart = [house, street].whereType<String>().join(' ').trim();
    final parts = <String>[
      if (streetPart.isNotEmpty) streetPart,
      ?suburb,
      if (city != null && city != suburb) city,
    ];

    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  static String _normalizeName(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _humanizeTag(String raw) {
    if (raw.isEmpty) return 'Venue';
    return raw
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  static String? _formatTagValue(String? raw) {
    final trimmed = _nonEmpty(raw);
    if (trimmed == null) return null;
    return trimmed
        .split(';')
        .map((item) => _humanizeTag(item.trim()))
        .where((item) => item.isNotEmpty)
        .join(' · ');
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      final cleaned = _nonEmpty(v);
      if (cleaned != null) return cleaned;
    }
    return null;
  }

  static String? _nonEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  @override
  void clearCache() {
    _cache = null;
    _rateLimitedUntil = null;
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class _CachedSnapshot {
  const _CachedSnapshot({
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.fetchedAt,
    required this.places,
  });

  final double latitude;
  final double longitude;
  final int radiusMeters;
  final DateTime fetchedAt;
  final List<NearbyPlace> places;
}

class _RequestKey {
  const _RequestKey(this.lat, this.lng, this.radius);

  final double lat;
  final double lng;
  final int radius;

  @override
  bool operator ==(Object other) =>
      other is _RequestKey &&
      other.lat == lat &&
      other.lng == lng &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(lat, lng, radius);
}
