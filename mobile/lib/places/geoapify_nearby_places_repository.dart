import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:http/http.dart' as http;

import '../config/worldlens_config.dart';
import '../models/nearby_place.dart';
import '../repositories/venue_repository.dart';
import 'geo_math.dart';
import 'nearby_places_repository.dart';

/// Optional Geoapify Places API implementation of [VenueRepository].
///
/// Activated only when a non-empty [apiKey] is provided (typically via
/// `--dart-define=GEOAPIFY_API_KEY=...`). Never stores secrets in source code
/// and requires zero paid dependency because WorldLens seamlessly falls back
/// to Overpass when unconfigured or unavailable.
class GeoapifyNearbyPlacesRepository implements VenueRepository {
  GeoapifyNearbyPlacesRepository({
    this.apiKey = '',
    Uri? endpoint,
    http.Client? client,
    this.userAgent = WorldLensConfig.appUserAgent,
    this.requestTimeout = const Duration(seconds: 10),
    this.cacheTtl = const Duration(minutes: 5),
    this.cacheDistanceMeters = 150.0,
    this.limit = 40,
    DateTime Function()? clock,
  }) : _endpoint =
           endpoint ?? Uri.parse(WorldLensConfig.geoapifyPlacesEndpoint),
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       _clock = clock ?? DateTime.now;

  static const String attributionText =
      'Powered by Geoapify · Data © OpenStreetMap contributors';

  /// Default Geoapify category set aligned with WorldLens discovery categories.
  static const List<String> defaultCategories = [
    'catering.cafe',
    'catering.restaurant',
    'catering.fast_food',
    'catering.bar',
    'catering.pub',
    'catering.ice_cream',
    'commercial.shopping_mall',
    'commercial.supermarket',
    'commercial.convenience',
    'commercial.department_store',
    'commercial.marketplace',
    'entertainment.cinema',
    'entertainment.culture',
    'entertainment.museum',
    'entertainment.theme_park',
    'entertainment.zoo',
    'leisure.park',
    'leisure.playground',
    'tourism.attraction',
    'tourism.sights',
    'education.college',
    'education.university',
    'education.school',
  ];

  final String apiKey;
  final Uri _endpoint;
  final http.Client _client;
  final bool _ownsClient;
  final String userAgent;
  final Duration requestTimeout;
  final Duration cacheTtl;
  final double cacheDistanceMeters;
  final int limit;
  final DateTime Function() _clock;

  _GeoapifyCacheSnapshot? _cache;
  Future<NearbyPlacesResult>? _inFlight;
  _GeoapifyRequestKey? _inFlightKey;

  bool get isConfigured => apiKey.trim().isNotEmpty;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    if (!isConfigured) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.serverError,
        message: 'Geoapify API key is not configured.',
      );
    }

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

    if (!forceRefresh && _cache != null && _cache!.radiusMeters == safeRadius) {
      final age = now.difference(_cache!.fetchedAt);
      final moved = GeoMath.distanceMeters(
        _cache!.latitude,
        _cache!.longitude,
        latitude,
        longitude,
      );
      if (age < cacheTtl && moved < cacheDistanceMeters) {
        return NearbyPlacesResult(
          places: _reprojectAndFilter(
            _cache!.places,
            latitude: latitude,
            longitude: longitude,
            maxRadiusMeters: safeRadius,
          ),
          fetchedAt: _cache!.fetchedAt,
          radiusMeters: safeRadius,
          fromCache: true,
          attribution: attributionText,
        );
      }
    }

    final key = _GeoapifyRequestKey(latitude, longitude, safeRadius);
    if (_inFlight != null && _inFlightKey != null) {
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
        return _inFlight!;
      }
    }

    final future = _performFetch(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: safeRadius,
    );
    _inFlight = future;
    _inFlightKey = key;

    try {
      return await future;
    } finally {
      if (identical(_inFlight, future)) {
        _inFlight = null;
        _inFlightKey = null;
      }
    }
  }

  Future<NearbyPlacesResult> _performFetch({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) async {
    final uri = buildPlacesUri(
      baseEndpoint: _endpoint,
      apiKey: apiKey.trim(),
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      limit: limit,
    );

    final sw = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {'User-Agent': userAgent, 'Accept': 'application/json'},
          )
          .timeout(requestTimeout);
    } on TimeoutException {
      sw.stop();
      _debugLog('Geoapify timeout elapsed=${sw.elapsedMilliseconds}ms');
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.timeout,
        message: 'Geoapify request timed out.',
      );
    } on SocketException {
      sw.stop();
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.networkUnavailable,
        message: 'Unable to reach Geoapify. Check network connection.',
      );
    } on http.ClientException {
      sw.stop();
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.networkUnavailable,
        message: 'Unable to reach Geoapify right now.',
      );
    }

    sw.stop();
    _debugLog(
      'Geoapify response status=${response.statusCode} '
      'elapsed=${sw.elapsedMilliseconds}ms bytes=${response.bodyBytes.length}',
    );

    if (response.statusCode == 429) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.rateLimited,
        message: 'Geoapify daily or per-second rate limit reached.',
      );
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.serverError,
        message: 'Geoapify API key rejected.',
      );
    }
    if (response.statusCode != 200) {
      throw NearbyPlacesException(
        type: NearbyPlacesFailureType.serverError,
        message: 'Geoapify returned HTTP ${response.statusCode}.',
      );
    }

    final places = parseGeoapifyResponse(
      response.body,
      userLatitude: latitude,
      userLongitude: longitude,
      maxRadiusMeters: radiusMeters,
    );

    final fetchedAt = _clock();
    _cache = _GeoapifyCacheSnapshot(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      fetchedAt: fetchedAt,
      places: places,
    );

    return NearbyPlacesResult(
      places: places,
      fetchedAt: fetchedAt,
      radiusMeters: radiusMeters,
      fromCache: false,
      attribution: attributionText,
    );
  }

  /// Builds a Geoapify `/v2/places` URL using `circle:lon,lat,radius`.
  static Uri buildPlacesUri({
    required Uri baseEndpoint,
    required String apiKey,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    int limit = 40,
    List<String> categories = defaultCategories,
  }) {
    final lat = latitude.toStringAsFixed(6);
    final lon = longitude.toStringAsFixed(6);
    return baseEndpoint.replace(
      queryParameters: <String, String>{
        'categories': categories.join(','),
        'filter': 'circle:$lon,$lat,$radiusMeters',
        'bias': 'proximity:$lon,$lat',
        'limit': '$limit',
        'apiKey': apiKey,
      },
    );
  }

  /// Parses Geoapify GeoJSON `FeatureCollection` into [NearbyPlace] records,
  /// preserving OSM identity where available and strictly enforcing radius.
  static List<NearbyPlace> parseGeoapifyResponse(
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
        message: 'Invalid JSON received from Geoapify.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Unexpected Geoapify response format.',
      );
    }

    final features = decoded['features'];
    if (features is! List) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.malformedResponse,
        message: 'Missing features in Geoapify response.',
      );
    }

    final places = <NearbyPlace>[];
    final seenIds = <String>{};

    for (final entry in features) {
      if (entry is! Map<String, dynamic>) continue;
      final place = _parseFeature(
        entry,
        userLatitude: userLatitude,
        userLongitude: userLongitude,
      );
      if (place == null) continue;
      if (maxRadiusMeters != null && place.distanceMeters > maxRadiusMeters) {
        continue;
      }
      if (!seenIds.add(place.id)) continue;
      places.add(place);
    }

    places.sort((a, b) {
      final dist = a.distanceMeters.compareTo(b.distanceMeters);
      if (dist != 0) return dist;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return places;
  }

  static NearbyPlace? _parseFeature(
    Map<String, dynamic> feature, {
    required double userLatitude,
    required double userLongitude,
  }) {
    final props = feature['properties'];
    final geom = feature['geometry'];
    if (props is! Map) return null;

    final name = _nonEmpty(props['name']?.toString());
    if (name == null) return null;

    double? lat = _toDouble(props['lat']);
    double? lon = _toDouble(props['lon']);
    if ((lat == null || lon == null) && geom is Map) {
      final coords = geom['coordinates'];
      if (coords is List && coords.length >= 2) {
        lon = _toDouble(coords[0]);
        lat = _toDouble(coords[1]);
      }
    }
    if (lat == null ||
        lon == null ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      return null;
    }

    final categories = props['categories'] is List
        ? (props['categories'] as List).whereType<String>().toList()
        : const <String>[];
    final classification = classifyGeoapifyCategories(categories);

    final datasource = props['datasource'];
    final rawDatasource = datasource is Map ? datasource['raw'] : null;
    final osmIdRaw = rawDatasource is Map ? rawDatasource['osm_id'] : null;
    final osmTypeRaw = rawDatasource is Map ? rawDatasource['osm_type'] : null;

    final osmType =
        (osmTypeRaw is String &&
            (osmTypeRaw == 'node' ||
                osmTypeRaw == 'way' ||
                osmTypeRaw == 'relation'))
        ? osmTypeRaw
        : 'geoapify';
    final osmId = osmIdRaw is int ? osmIdRaw : name.hashCode.abs();
    final placeId = osmType != 'geoapify'
        ? 'osm:$osmType:$osmId'
        : 'geoapify:${props['place_id'] ?? osmId}';

    final distance = GeoMath.distanceMeters(
      userLatitude,
      userLongitude,
      lat,
      lon,
    );
    final bearing = GeoMath.bearingDegrees(
      userLatitude,
      userLongitude,
      lat,
      lon,
    );

    final contact = props['contact'];
    final website =
        _nonEmpty(props['website']?.toString()) ??
        (contact is Map ? _nonEmpty(contact['website']?.toString()) : null);
    final phone =
        _nonEmpty(props['phone']?.toString()) ??
        (contact is Map ? _nonEmpty(contact['phone']?.toString()) : null);
    final openingHours = _nonEmpty(props['opening_hours']?.toString());
    final address =
        _nonEmpty(props['formatted']?.toString()) ??
        _nonEmpty(props['address_line2']?.toString());

    return NearbyPlace(
      id: placeId,
      osmType: osmType,
      osmId: osmId,
      name: name,
      category: classification.$1,
      rawCategoryLabel: classification.$2,
      latitude: lat,
      longitude: lon,
      distanceMeters: distance,
      bearingDegrees: bearing,
      address: address,
      openingHours: openingHours,
      website: website,
      phone: phone,
      sourceAttribution: 'Geoapify / OpenStreetMap',
    );
  }

  /// Maps Geoapify dot-delimited category tags to WorldLens categories.
  static (NearbyPlaceCategory, String) classifyGeoapifyCategories(
    List<String> categories,
  ) {
    final lower = categories.map((c) => c.toLowerCase()).toList();
    bool hasPrefix(String prefix) =>
        lower.any((c) => c == prefix || c.startsWith('$prefix.'));

    if (hasPrefix('education.college')) {
      return (NearbyPlaceCategory.education, 'College');
    }
    if (hasPrefix('education.university')) {
      return (NearbyPlaceCategory.education, 'University');
    }
    if (hasPrefix('education.school') || hasPrefix('education')) {
      return (NearbyPlaceCategory.education, 'Education');
    }
    if (hasPrefix('catering.cafe')) {
      return (NearbyPlaceCategory.cafe, 'Cafe');
    }
    if (hasPrefix('catering.restaurant') || hasPrefix('catering.fast_food')) {
      return (NearbyPlaceCategory.restaurant, 'Restaurant');
    }
    if (hasPrefix('catering.bar') || hasPrefix('catering.pub')) {
      return (NearbyPlaceCategory.entertainment, 'Bar');
    }
    if (hasPrefix('entertainment.cinema')) {
      return (NearbyPlaceCategory.cinema, 'Cinema');
    }
    if (hasPrefix('entertainment')) {
      return (NearbyPlaceCategory.entertainment, 'Entertainment');
    }
    if (hasPrefix('commercial.shopping_mall') ||
        hasPrefix('commercial.department_store') ||
        hasPrefix('commercial.marketplace')) {
      return (NearbyPlaceCategory.mall, 'Mall');
    }
    if (hasPrefix('commercial.convenience') ||
        hasPrefix('commercial.supermarket')) {
      return (NearbyPlaceCategory.convenience, 'Convenience');
    }
    if (hasPrefix('commercial')) {
      return (NearbyPlaceCategory.shopping, 'Shopping');
    }
    if (hasPrefix('leisure.park') || hasPrefix('leisure.playground')) {
      return (NearbyPlaceCategory.park, 'Park');
    }
    if (hasPrefix('tourism')) {
      return (NearbyPlaceCategory.attraction, 'Attraction');
    }
    return (NearbyPlaceCategory.other, 'Venue');
  }

  static List<NearbyPlace> _reprojectAndFilter(
    List<NearbyPlace> places, {
    required double latitude,
    required double longitude,
    required int maxRadiusMeters,
  }) {
    final result = places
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
    result.sort((a, b) {
      final dist = a.distanceMeters.compareTo(b.distanceMeters);
      if (dist != 0) return dist;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return result;
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[WorldLens/Geoapify] $message');
    }
  }

  @override
  void clearCache() {
    _cache = null;
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class _GeoapifyCacheSnapshot {
  const _GeoapifyCacheSnapshot({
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

class _GeoapifyRequestKey {
  const _GeoapifyRequestKey(this.lat, this.lng, this.radius);

  final double lat;
  final double lng;
  final int radius;
}
