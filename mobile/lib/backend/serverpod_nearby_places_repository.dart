import 'dart:async';

import '../models/nearby_place.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_repository.dart';

/// Function signature invoking the Serverpod `VenueEndpoint.searchNearby`
/// operation via the generated `backend_client` once `serverpod generate` runs.
typedef BackendNearbySearchCall = Future<List<NearbyPlace>> Function({
  required double latitude,
  required double longitude,
  required int radiusMeters,
  String? category,
});

/// Client repository wrapper for server-side Google Places API (New) Nearby
/// Search exposed by Serverpod (`VenueEndpoint.searchNearby`).
///
/// Security:
/// - No Google Places API key ever lives in Flutter or APK assets.
/// - Caches successful results keyed by `(lat, lng, radiusMeters, category)`.
/// - Never caches provider failures as empty results.
class ServerpodNearbyPlacesRepository implements NearbyPlacesRepository {
  ServerpodNearbyPlacesRepository({
    required this._searchCall,
    this.requestTimeout = const Duration(seconds: 6),
    this.cacheTtl = const Duration(minutes: 3),
    this.attributionText = 'Google Maps · Verified venue records',
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BackendNearbySearchCall _searchCall;
  final Duration requestTimeout;
  final Duration cacheTtl;
  final String attributionText;
  final DateTime Function() _clock;

  final Map<String, ({DateTime fetchedAt, List<NearbyPlace> places})> _cache =
      {};

  String _cacheKey(
    double latitude,
    double longitude,
    int radiusMeters,
    String category,
  ) {
    return '${latitude.toStringAsFixed(3)}|${longitude.toStringAsFixed(3)}|$radiusMeters|$category';
  }

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    String? category,
    bool forceRefresh = false,
  }) async {
    final safeRadius = radiusMeters.clamp(100, 50000);
    final normalizedCat = (category ?? 'all').trim().toLowerCase();
    final key = _cacheKey(latitude, longitude, safeRadius, normalizedCat);
    final now = _clock();

    if (!forceRefresh) {
      final cached = _cache[key];
      if (cached != null && now.difference(cached.fetchedAt) < cacheTtl) {
        return NearbyPlacesResult(
          places: _reprojectAndFilter(
            cached.places,
            latitude: latitude,
            longitude: longitude,
            maxRadiusMeters: safeRadius,
          ),
          fetchedAt: cached.fetchedAt,
          radiusMeters: safeRadius,
          fromCache: true,
          attribution: attributionText,
        );
      }
    }

    final List<NearbyPlace> raw;
    try {
      raw = await _searchCall(
        latitude: latitude,
        longitude: longitude,
        radiusMeters: safeRadius,
        category: normalizedCat,
      ).timeout(requestTimeout);
    } on TimeoutException {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.timeout,
        message: 'Nearby search timed out. Showing fallback results.',
      );
    } catch (_) {
      throw const NearbyPlacesException(
        type: NearbyPlacesFailureType.networkUnavailable,
        message: 'Dynamic nearby search unavailable right now.',
      );
    }

    final filtered = _reprojectAndFilter(
      raw,
      latitude: latitude,
      longitude: longitude,
      maxRadiusMeters: safeRadius,
    );

    _cache[key] = (fetchedAt: now, places: filtered);

    return NearbyPlacesResult(
      places: filtered,
      fetchedAt: now,
      radiusMeters: safeRadius,
      fromCache: false,
      attribution: attributionText,
    );
  }

  List<NearbyPlace> _reprojectAndFilter(
    List<NearbyPlace> items, {
    required double latitude,
    required double longitude,
    required int maxRadiusMeters,
  }) {
    final result = items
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
    result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return result;
  }

  @override
  void clearCache() => _cache.clear();
}
