import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'venue_matcher.dart';

String? serverSecret(
  Map<String, String> passwords,
  String name, [
  String? env,
]) {
  final value = passwords[name]?.trim();
  if (value != null && value.isNotEmpty) return value;
  final fallback = Platform.environment[env ?? name]?.trim();
  return fallback == null || fallback.isEmpty ? null : fallback;
}

class OcrQuery {
  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .replaceAll(
        RegExp(
          r'\b(camera|scan|rescan|flash|battery|loading|auto scan|worldlens)\b',
        ),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String searchText(String input) {
    final lines = input
        .split(RegExp(r'[\n\r]+'))
        .map((s) => s.trim())
        .where((s) => normalize(s).length >= 3)
        .toList();
    if (lines.isEmpty) return '';
    return lines
        .map(normalize)
        .where((s) => s.isNotEmpty)
        .join(' ')
        .split(' ')
        .take(24)
        .join(' ');
  }

  static bool plausible(String input) {
    final text = normalize(input);
    return text.length >= 4 && RegExp(r'\p{L}', unicode: true).hasMatch(text);
  }

  static bool supportsName(String query, String name) {
    final q = normalize(query);
    final n = normalize(name);
    if (n.isEmpty) return false;
    if (' $q '.contains(' $n ')) return true;
    const generic = {
      'the',
      'of',
      'and',
      'college',
      'university',
      'institute',
      'school',
      'building',
      'campus',
      'road',
      'india',
      'hyderabad',
    };
    final words = n
        .split(' ')
        .where((w) => w.length >= 3 && !generic.contains(w))
        .toSet();
    final tokens = q.split(' ').toSet();
    return words.isNotEmpty &&
        words.where(tokens.contains).length / words.length >= 0.75;
  }
}

class PlaceCandidate {
  const PlaceCandidate({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.provider,
    this.address,
    this.website,
  });
  final String id, name, provider;
  final double lat, lng;
  final String? address, website;

  double distanceTo(PlaceCandidate other) {
    const radians = math.pi / 180;
    final a = math.sin((other.lat - lat) * radians / 2);
    final b = math.sin((other.lng - lng) * radians / 2);
    final h =
        a * a + math.cos(lat * radians) * math.cos(other.lat * radians) * b * b;
    return 12742000 * math.asin(math.sqrt(h.clamp(0.0, 1.0)));
  }
}

abstract class PlaceProvider {
  Future<PlaceCandidate?> search(String query, double? lat, double? lng);
}

class GooglePlacesProvider implements PlaceProvider {
  GooglePlacesProvider(this.client, this.key);
  final http.Client client;
  final String key;
  static const timeout = Duration(seconds: 5);
  static const Duration nearbyCacheTtl = Duration(minutes: 3);
  static const Duration reviewsCacheTtl = Duration(minutes: 15);
  static final Map<String, ({DateTime fetchedAt, List<DiscoveredPlace> places})>
  _nearbyCache = {};
  static final Map<String, ({DateTime fetchedAt, OnlineReviewsResponse data})>
  _reviewsCache = {};

  static void clearNearbyCacheForTesting() => _nearbyCache.clear();
  static void clearReviewsCacheForTesting() => _reviewsCache.clear();

  /// Resolves a Google Place ID strictly when a single unambiguous match
  /// supports [query]. Never attaches reviews from a similarly named place.
  Future<({String? placeId, bool ambiguous})> resolveUnambiguousPlaceId(
    String query,
    double? lat,
    double? lng,
  ) async {
    final body = <String, dynamic>{'textQuery': query, 'pageSize': 5};
    if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
      body['locationBias'] = {
        'circle': {
          'center': {'latitude': lat, 'longitude': lng},
          'radius': 50000.0,
        },
      };
    }

    final response = await client
        .post(
          Uri.parse('https://places.googleapis.com/v1/places:searchText'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask': 'places.id,places.displayName',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      return (placeId: null, ambiguous: false);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final matches = <String>{};
    for (final p in (data['places'] as List? ?? []).whereType<Map>()) {
      final id = p['id'] as String?;
      final name = p['displayName']?['text'] as String?;
      if (id == null || name == null) continue;
      // Treat both exact/subset matches and superset sub-building matches
      // (e.g. "CMR Technical Campus" vs "CMR Technical Campus Auditorium")
      // as competing candidates so we never pick the wrong building.
      if (OcrQuery.supportsName(query, name) ||
          OcrQuery.supportsName(name, query)) {
        matches.add(id);
      }
    }

    if (matches.isEmpty) return (placeId: null, ambiguous: false);
    if (matches.length > 1) return (placeId: null, ambiguous: true);
    return (placeId: matches.single, ambiguous: false);
  }

  /// Fetches live online reviews from Google Places API (New) Place Details.
  ///
  /// Uses minimal explicit field mask, 5s timeout, and 15-minute in-memory TTL
  /// cache (never stores external review content in PostgreSQL and never caches
  /// error/quota responses).
  Future<OnlineReviewsResponse> fetchOnlineReviews(
    String rawPlaceId, {
    bool useCache = true,
  }) async {
    final placeId = rawPlaceId.startsWith('google_places:')
        ? rawPlaceId.substring('google_places:'.length).trim()
        : rawPlaceId.trim();
    if (placeId.isEmpty) {
      return OnlineReviewsResponse(
        reviews: const [],
        attribution: 'Google Maps',
        status: 'notFound',
        errorMessage: 'Missing Google Place ID.',
      );
    }

    final now = DateTime.now().toUtc();
    if (useCache) {
      final cached = _reviewsCache[placeId];
      if (cached != null &&
          now.difference(cached.fetchedAt) < reviewsCacheTtl) {
        return cached.data;
      }
    }

    final http.Response response;
    try {
      response = await client
          .get(
            Uri.https('places.googleapis.com', '/v1/places/$placeId'),
            headers: {
              'X-Goog-Api-Key': key,
              'X-Goog-FieldMask':
                  'displayName,rating,userRatingCount,reviews,googleMapsUri',
            },
          )
          .timeout(timeout);
    } on TimeoutException {
      return OnlineReviewsResponse(
        placeId: placeId,
        reviews: const [],
        attribution: 'Google Maps',
        status: 'error',
        errorMessage: 'Google Places request timed out.',
      );
    } catch (_) {
      return OnlineReviewsResponse(
        placeId: placeId,
        reviews: const [],
        attribution: 'Google Maps',
        status: 'error',
        errorMessage: 'Could not reach Google Places right now.',
      );
    }

    if (response.statusCode == 404) {
      return OnlineReviewsResponse(
        placeId: placeId,
        reviews: const [],
        attribution: 'Google Maps',
        status: 'notFound',
        errorMessage: 'Place not found on Google Maps.',
      );
    }
    if (response.statusCode == 403 || response.statusCode == 429) {
      return OnlineReviewsResponse(
        placeId: placeId,
        reviews: const [],
        attribution: 'Google Maps',
        status: 'unavailable',
        errorMessage: 'Google Places quota or API restriction reached.',
      );
    }
    if (response.statusCode != 200) {
      return OnlineReviewsResponse(
        placeId: placeId,
        reviews: const [],
        attribution: 'Google Maps',
        status: 'error',
        errorMessage:
            'Google Places returned HTTP ${response.statusCode}.',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final reviews = <OnlineReview>[];
    for (final r in (data['reviews'] as List? ?? []).whereType<Map>()) {
      final ratingNum = r['rating'] as num?;
      final text = r['text']?['text'] as String? ??
          r['originalText']?['text'] as String? ??
          '';
      if (ratingNum == null) continue;
      final author = r['authorAttribution'] is Map
          ? r['authorAttribution'] as Map
          : const {};
      final publishRaw = r['publishTime'] as String?;

      reviews.add(
        OnlineReview(
          authorName:
              (author['displayName'] as String?)?.trim().isNotEmpty == true
                  ? (author['displayName'] as String).trim()
                  : 'Google user',
          authorPhotoUrl: author['photoUri'] as String?,
          authorUri: author['uri'] as String?,
          rating: ratingNum.toInt().clamp(1, 5),
          text: text.trim(),
          relativePublishTime: r['relativePublishTimeDescription'] as String?,
          publishTime:
              publishRaw == null ? null : DateTime.tryParse(publishRaw)?.toUtc(),
          googleMapsUri: r['googleMapsUri'] as String?,
        ),
      );
    }

    final result = OnlineReviewsResponse(
      placeId: placeId,
      displayName: data['displayName']?['text'] as String?,
      rating: (data['rating'] as num?)?.toDouble(),
      userRatingCount: (data['userRatingCount'] as num?)?.toInt(),
      reviews: reviews,
      googleMapsUri: data['googleMapsUri'] as String?,
      attribution: 'Google Maps',
      status: reviews.isEmpty ? 'empty' : 'ok',
    );

    if (useCache) {
      _reviewsCache[placeId] = (fetchedAt: now, data: result);
    }
    return result;
  }

  /// Official Google Places API (New) Table A supported types per WorldLens category.
  static List<String> googleTypesForCategory(String? category) {
    switch ((category ?? 'all').trim().toLowerCase()) {
      case 'restaurant':
      case 'restaurants':
        return const ['restaurant', 'fast_food_restaurant', 'bakery'];
      case 'cafe':
      case 'cafes':
        return const ['cafe', 'coffee_shop', 'tea_house'];
      case 'shopping':
        return const [
          'shopping_mall',
          'department_store',
          'clothing_store',
          'electronics_store',
          'store',
          'supermarket',
        ];
      case 'convenience':
        return const ['convenience_store', 'supermarket', 'grocery_store'];
      case 'mall':
      case 'malls':
        return const ['shopping_mall', 'department_store'];
      case 'cinema':
        return const ['movie_theater'];
      case 'entertainment':
        return const [
          'amusement_park',
          'bowling_alley',
          'night_club',
          'bar',
          'performing_arts_theater',
          'movie_theater',
        ];
      case 'park':
      case 'parks':
        return const ['park', 'national_park', 'playground'];
      case 'attraction':
      case 'attractions':
        return const [
          'tourist_attraction',
          'museum',
          'art_gallery',
          'zoo',
          'aquarium',
        ];
      case 'education':
        // Note: Google Places API (New) Table A supports university, school, library.
        return const ['university', 'school', 'library'];
      default:
        return const [
          'restaurant',
          'cafe',
          'shopping_mall',
          'park',
          'tourist_attraction',
          'university',
          'movie_theater',
          'supermarket',
        ];
    }
  }

  /// Maps Google Places `primaryType` / `types` to WorldLens category + label.
  static ({String category, String label}) mapGoogleCategory(
    String? primaryType,
    List<String> types,
  ) {
    final ordered = <String>[
      if (primaryType != null && primaryType.isNotEmpty) primaryType,
      ...types,
    ].map((t) => t.toLowerCase()).toList();

    bool hasAny(Set<String> set) => ordered.any(set.contains);

    if (hasAny(const {'cafe', 'coffee_shop', 'tea_house'})) {
      return (category: 'cafe', label: 'Cafe');
    }
    if (hasAny(const {'restaurant', 'fast_food_restaurant', 'bakery'})) {
      return (category: 'restaurant', label: 'Restaurant');
    }
    if (hasAny(const {'movie_theater'})) {
      return (category: 'cinema', label: 'Cinema');
    }
    if (hasAny(const {
      'amusement_park',
      'bowling_alley',
      'night_club',
      'bar',
      'performing_arts_theater',
    })) {
      return (category: 'entertainment', label: 'Entertainment');
    }
    if (hasAny(const {'shopping_mall', 'department_store'})) {
      return (category: 'mall', label: 'Mall');
    }
    if (hasAny(const {'convenience_store', 'supermarket', 'grocery_store'})) {
      return (category: 'convenience', label: 'Convenience');
    }
    if (hasAny(const {'clothing_store', 'electronics_store', 'store'})) {
      return (category: 'shopping', label: 'Shopping');
    }
    if (hasAny(const {'park', 'national_park', 'playground'})) {
      return (category: 'park', label: 'Park');
    }
    if (hasAny(const {
      'tourist_attraction',
      'museum',
      'art_gallery',
      'zoo',
      'aquarium',
    })) {
      return (category: 'attraction', label: 'Attraction');
    }
    if (hasAny(const {'university', 'school', 'library'})) {
      return (category: 'education', label: 'Education');
    }
    return (category: 'other', label: 'Venue');
  }

  /// Dynamic Google Places API (New) Nearby Search (`places:searchNearby`).
  ///
  /// Uses current GPS coordinates, actual clamped radius (up to 50,000 m),
  /// explicit minimal field mask (no wildcard), and caches successful responses
  /// keyed by `(lat, lng, radius, category)`. Never caches failures.
  Future<List<DiscoveredPlace>> searchNearby({
    required double latitude,
    required double longitude,
    required int radiusMeters,
    String? category,
    int maxResultCount = 20,
    bool useCache = true,
  }) async {
    final safeRadius = radiusMeters.clamp(100, 50000);
    final normalizedCat = (category ?? 'all').trim().toLowerCase();
    final cacheKey =
        '${latitude.toStringAsFixed(3)}|${longitude.toStringAsFixed(3)}|$safeRadius|$normalizedCat';
    final now = DateTime.now().toUtc();

    if (useCache) {
      final cached = _nearbyCache[cacheKey];
      if (cached != null && now.difference(cached.fetchedAt) < nearbyCacheTtl) {
        return cached.places;
      }
    }

    final body = <String, dynamic>{
      'includedTypes': googleTypesForCategory(normalizedCat),
      'maxResultCount': maxResultCount.clamp(1, 20),
      'rankPreference': 'DISTANCE',
      'locationRestriction': {
        'circle': {
          'center': {'latitude': latitude, 'longitude': longitude},
          'radius': safeRadius.toDouble(),
        },
      },
    };

    final response = await client
        .post(
          Uri.parse('https://places.googleapis.com/v1/places:searchNearby'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask':
                'places.id,places.displayName,places.location,places.formattedAddress,places.types,places.primaryType,places.rating,places.userRatingCount,places.websiteUri,places.googleMapsUri',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw StateError(
        'Google Places Nearby Search returned HTTP ${response.statusCode}.',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = <DiscoveredPlace>[];
    final origin = PlaceCandidate(
      id: 'origin',
      name: 'origin',
      lat: latitude,
      lng: longitude,
      provider: 'gps',
    );

    for (final p in (data['places'] as List? ?? []).whereType<Map>()) {
      final id = p['id'] as String?;
      final name = p['displayName']?['text'] as String?;
      final loc = p['location'] as Map?;
      if (id == null || name == null || name.trim().isEmpty || loc == null) {
        continue;
      }
      final lat = (loc['latitude'] as num?)?.toDouble();
      final lng = (loc['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null || !lat.isFinite || !lng.isFinite) {
        continue;
      }

      // Enforce strict circular distance boundary matching requested radius.
      final dist = origin.distanceTo(
        PlaceCandidate(
          id: id,
          name: name,
          lat: lat,
          lng: lng,
          provider: 'google_places',
        ),
      );
      if (dist > safeRadius) continue;

      final types = (p['types'] is List)
          ? (p['types'] as List).whereType<String>().toList()
          : const <String>[];
      final mapped = mapGoogleCategory(p['primaryType'] as String?, types);

      results.add(
        DiscoveredPlace(
          id: 'google_places:$id',
          name: name.trim(),
          category: mapped.category,
          rawCategoryLabel: mapped.label,
          latitude: lat,
          longitude: lng,
          address: p['formattedAddress'] as String?,
          website: p['websiteUri'] as String?,
          googleMapsUri: p['googleMapsUri'] as String?,
          rating: (p['rating'] as num?)?.toDouble(),
          userRatingCount: (p['userRatingCount'] as num?)?.toInt(),
          source: 'google_places',
          isVerified: false,
        ),
      );
    }

    if (useCache) {
      _nearbyCache[cacheKey] = (fetchedAt: now, places: results);
    }
    return results;
  }

  @override
  Future<PlaceCandidate?> search(String query, double? lat, double? lng) async {
    final body = <String, dynamic>{'textQuery': query, 'pageSize': 5};
    if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
      body['locationBias'] = {
        'circle': {
          'center': {'latitude': lat, 'longitude': lng},
          'radius': 50000.0,
        },
      };
    }
    final response = await client
        .post(
          Uri.parse('https://places.googleapis.com/v1/places:searchText'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask':
                'places.id,places.displayName,places.location,places.formattedAddress',
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    for (final p in (data['places'] as List? ?? []).whereType<Map>()) {
      final name = p['displayName']?['text'] as String?;
      final loc = p['location'] as Map?;
      final id = p['id'] as String?;
      if (name == null ||
          id == null ||
          loc == null ||
          !OcrQuery.supportsName(query, name)) {
        continue;
      }
      final lat = (loc['latitude'] as num?)?.toDouble();
      final lng = (loc['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      return PlaceCandidate(
        id: id,
        name: name,
        lat: lat,
        lng: lng,
        provider: 'google_places',
        address: p['formattedAddress'] as String?,
      );
    }
    return null;
  }

  Future<({double? rating, int? count, List<SourcedReview> reviews})?> details(
    String id,
  ) async {
    final response = await client
        .get(
          Uri.https('places.googleapis.com', '/v1/places/$id'),
          headers: {
            'X-Goog-Api-Key': key,
            'X-Goog-FieldMask': 'rating,userRatingCount,reviews,googleMapsUri',
          },
        )
        .timeout(timeout);
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final reviews = <SourcedReview>[];
    for (final r in (data['reviews'] as List? ?? []).whereType<Map>()) {
      final text = r['text']?['text'] as String?;
      final rating = r['rating'] as num?;
      if (text == null || rating == null) continue;
      reviews.add(
        SourcedReview(
          source: 'google_places',
          author:
              r['authorAttribution']?['displayName'] as String? ??
              'Google user',
          rating: rating.toInt(),
          text: text,
          sourceUrl:
              r['googleMapsUri'] as String? ?? data['googleMapsUri'] as String?,
        ),
      );
    }
    return (
      rating: (data['rating'] as num?)?.toDouble(),
      count: data['userRatingCount'] as int?,
      reviews: reviews,
    );
  }
}

class NominatimProvider implements PlaceProvider {
  NominatimProvider(this.client);
  final http.Client client;
  static DateTime? _lastRequest;
  static Future<void> _gate = Future.value();

  @override
  Future<PlaceCandidate?> search(String query, double? lat, double? lng) {
    final completer = Completer<PlaceCandidate?>();
    _gate = _gate.catchError((Object _) {}).then((_) async {
      try {
        final last = _lastRequest;
        if (last != null) {
          final delay =
              const Duration(seconds: 1) - DateTime.now().difference(last);
          if (delay > Duration.zero) await Future<void>.delayed(delay);
        }
        _lastRequest = DateTime.now();
        final response = await client
            .get(
              Uri.https('nominatim.openstreetmap.org', '/search', {
                'q': query,
                'format': 'jsonv2',
                'limit': '5',
              }),
              headers: {
                'User-Agent': 'WorldLens/1.0',
                'Accept': 'application/json',
              },
            )
            .timeout(const Duration(seconds: 5));
        if (response.statusCode != 200) {
          completer.complete(null);
          return;
        }
        for (final p in (jsonDecode(response.body) as List).whereType<Map>()) {
          final name =
              (p['name'] as String?) ??
              (p['display_name'] as String? ?? '').split(',').first;
          final lat = double.tryParse(p['lat']?.toString() ?? '');
          final lng = double.tryParse(p['lon']?.toString() ?? '');
          if (lat == null ||
              lng == null ||
              !OcrQuery.supportsName(query, name)) {
            continue;
          }
          completer.complete(
            PlaceCandidate(
              id: '${p['osm_type']}:${p['osm_id']}',
              name: name,
              lat: lat,
              lng: lng,
              provider: 'osm',
              address: p['display_name'] as String?,
            ),
          );
          return;
        }
        completer.complete(null);
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
}

class UniversalVenueResolver {
  UniversalVenueResolver({required this.google, required this.osm});
  final PlaceProvider? google;
  final PlaceProvider osm;
  static const ttl = Duration(hours: 12);
  static final Map<String, Future<VenueResolutionResult>> _inFlight = {};

  Future<VenueResolutionResult> resolve(
    Session session,
    String text, {
    double? latitude,
    double? longitude,
  }) {
    final query = OcrQuery.searchText(text);
    final key = OcrQuery.normalize(query);
    if (!OcrQuery.plausible(key)) {
      return Future.value(
        VenueResolutionResult(status: 'notFound', source: 'no_match'),
      );
    }
    final existing = _inFlight[key];
    if (existing != null) return existing;
    final future = _resolve(session, query, key, latitude, longitude);
    _inFlight[key] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
  }

  Future<VenueResolutionResult> _resolve(
    Session session,
    String query,
    String key,
    double? lat,
    double? lng,
  ) async {
    final verified = await Venue.db.find(
      session,
      where: (t) => t.isVerified.equals(true),
    );
    final match = BackendVenueMatcher.resolve(query, verified);
    if (match.status == 'matched') {
      match.source = 'backend_verified';
      return match;
    }
    final cached = await ExternalVenueCache.db.findFirstRow(
      session,
      where: (t) => t.queryKey.equals(key),
    );
    if (cached != null &&
        DateTime.now().toUtc().difference(cached.refreshedAt) < ttl) {
      final venue = await Venue.db.findFirstRow(
        session,
        where: (t) => t.venueKey.equals(cached.venueKey),
      );
      if (venue != null) {
        return VenueResolutionResult(
          status: 'matched',
          venue: venue,
          source: cached.provider,
        );
      }
    }
    // Google search and OSM search use the OCR text. GPS only biases Google.
    PlaceCandidate? candidate;
    for (final provider in [?google, osm]) {
      try {
        candidate = await provider.search(query, lat, lng);
        if (candidate != null) break;
      } catch (_) {
        /* Try the next provider. */
      }
    }
    if (candidate == null) {
      return VenueResolutionResult(status: 'notFound', source: 'no_match');
    }
    if (candidate.provider == 'google_places') {
      try {
        final extra = await osm
            .search(query, null, null)
            .timeout(const Duration(seconds: 2));
        if (extra != null && candidate.distanceTo(extra) <= 500) {
          candidate = PlaceCandidate(
            id: candidate.id,
            name: candidate.name,
            lat: candidate.lat,
            lng: candidate.lng,
            provider: candidate.provider,
            address: candidate.address ?? extra.address,
            website: candidate.website ?? extra.website,
          );
        }
      } catch (_) {
        // Enrichment is optional.
      }
    }
    final resolved = candidate!;
    final now = DateTime.now().toUtc();
    final venueKey = '${resolved.provider}:${resolved.id}';
    var venue = await Venue.db.findFirstRow(
      session,
      where: (t) => t.venueKey.equals(venueKey),
    );
    if (venue == null) {
      final row = Venue(
        venueKey: venueKey,
        canonicalName: resolved.name,
        aliases: [],
        category: 'other',
        address: resolved.address,
        latitude: resolved.lat,
        longitude: resolved.lng,
        website: resolved.website,
        isVerified: false,
        createdAt: now,
        updatedAt: now,
      );
      try {
        venue = await Venue.db.insertRow(session, row);
      } catch (_) {
        venue = await Venue.db.findFirstRow(
          session,
          where: (t) => t.venueKey.equals(venueKey),
        );
        if (venue == null) rethrow;
      }
    }
    // Never update an existing verified venue.
    final cache = ExternalVenueCache(
      queryKey: key,
      venueKey: venueKey,
      provider: resolved.provider,
      externalId: resolved.id,
      refreshedAt: now,
    );
    if (cached != null) {
      cache.id = cached.id;
      await ExternalVenueCache.db.updateRow(session, cache);
    } else {
      try {
        await ExternalVenueCache.db.insertRow(session, cache);
      } catch (_) {
        /* Concurrent insert. */
      }
    }
    return VenueResolutionResult(
      status: 'matched',
      venue: venue,
      source: resolved.provider,
    );
  }
}
