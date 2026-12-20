import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../data/verified_venues.dart';
import '../models/nearby_place.dart';
import '../repositories/venue_repository.dart';
import 'geo_math.dart';
import 'geoapify_nearby_places_repository.dart';
import 'nearby_places_repository.dart';

/// Multi-provider [VenueRepository] composing:
/// 1. Verified venue registry ([VerifiedVenueCatalog]) — highest priority.
/// 2. Optional [GeoapifyNearbyPlacesRepository] (used only when an API key is
///    configured via `--dart-define=GEOAPIFY_API_KEY=...`).
/// 3. Keyless OpenStreetMap Overpass fallback ([fallbackRepository]).
///
/// Guarantees strict numeric radius enforcement, cross-provider deduplication,
/// combined source attribution, and graceful fallback without ever fabricating
/// venue records.
class CompositeVenueRepository implements VenueRepository {
  CompositeVenueRepository({
    this.geoapifyRepository,
    required this.fallbackRepository,
    this.venueCatalog = const VerifiedVenueCatalog(),
    this.dedupeDistanceMeters = 50.0,
    this.maxResults = 120,
  });

  final GeoapifyNearbyPlacesRepository? geoapifyRepository;
  final NearbyPlacesRepository fallbackRepository;
  final VerifiedVenueCatalog venueCatalog;
  final double dedupeDistanceMeters;
  final int maxResults;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    bool forceRefresh = false,
  }) async {
    NearbyPlacesResult? externalResult;
    var usedGeoapify = false;

    final geoapify = geoapifyRepository;
    if (geoapify != null && geoapify.isConfigured) {
      try {
        externalResult = await geoapify.fetchNearby(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          forceRefresh: forceRefresh,
        );
        usedGeoapify = true;
      } on NearbyPlacesException catch (e) {
        _debugLog(
          'Geoapify failed (${e.type}); falling back to Overpass provider.',
        );
      } catch (_) {
        _debugLog('Geoapify unexpected error; falling back to Overpass.');
      }
    }

    if (externalResult == null) {
      try {
        externalResult = await fallbackRepository.fetchNearby(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          forceRefresh: forceRefresh,
        );
      } on NearbyPlacesException {
        // Only throw when no verified venues exist in range; otherwise surface
        // genuine verified campus records honestly with attribution.
        final verifiedOnly = venueCatalog.mergeIntoPlaces(
          const [],
          userLatitude: latitude,
          userLongitude: longitude,
          maxRadiusMeters: radiusMeters,
        );
        if (verifiedOnly.isEmpty) {
          rethrow;
        }
        return NearbyPlacesResult(
          places: verifiedOnly,
          fetchedAt: DateTime.now(),
          radiusMeters: radiusMeters,
          fromCache: false,
          attribution: _buildAttribution(
            externalAttribution: null,
            hasVerified: true,
          ),
        );
      }
    }

    final deduplicated = deduplicatePlaces(
      externalResult.places,
      distanceThresholdMeters: dedupeDistanceMeters,
    );

    final merged = venueCatalog.mergeIntoPlaces(
      deduplicated,
      userLatitude: latitude,
      userLongitude: longitude,
      maxRadiusMeters: radiusMeters,
    );
    final capped =
        merged.length > maxResults ? merged.take(maxResults).toList() : merged;

    final hasVerified = capped.any((p) => p.isVerified);
    final attribution = _buildAttribution(
      externalAttribution: usedGeoapify
          ? GeoapifyNearbyPlacesRepository.attributionText
          : externalResult.attribution,
      hasVerified: hasVerified,
    );

    return NearbyPlacesResult(
      places: capped,
      fetchedAt: externalResult.fetchedAt,
      radiusMeters: radiusMeters,
      fromCache: externalResult.fromCache,
      attribution: attribution,
    );
  }

  /// Deduplicates venues across providers by exact canonical ID or normalized
  /// name within [distanceThresholdMeters], preferring richer verified metadata.
  static List<NearbyPlace> deduplicatePlaces(
    List<NearbyPlace> places, {
    double distanceThresholdMeters = 50.0,
  }) {
    final result = <NearbyPlace>[];
    for (final candidate in places) {
      final normalizedName = VerifiedVenueCatalog.normalizeText(candidate.name);
      final matchIndex = result.indexWhere((existing) {
        if (existing.id == candidate.id) return true;
        if (normalizedName.isEmpty) return false;
        if (VerifiedVenueCatalog.normalizeText(existing.name) !=
            normalizedName) {
          return false;
        }
        return GeoMath.distanceMeters(
              existing.latitude,
              existing.longitude,
              candidate.latitude,
              candidate.longitude,
            ) <=
            distanceThresholdMeters;
      });

      if (matchIndex < 0) {
        result.add(candidate);
      } else if (_richnessScore(candidate) > _richnessScore(result[matchIndex])) {
        result[matchIndex] = candidate;
      }
    }
    return result;
  }

  static int _richnessScore(NearbyPlace place) {
    var score = 0;
    if (place.isVerified) score += 10;
    if (place.description != null) score++;
    if (place.address != null) score++;
    if (place.openingHours != null) score++;
    if (place.website != null) score++;
    if (place.phone != null) score++;
    if (place.cuisine != null) score++;
    if (place.osmType != 'geoapify') score++;
    return score;
  }

  static String _buildAttribution({
    required String? externalAttribution,
    required bool hasVerified,
  }) {
    if (externalAttribution == null || externalAttribution.isEmpty) {
      return hasVerified
          ? 'Verified WorldLens campus records · Live provider unavailable'
          : 'Data © OpenStreetMap contributors';
    }
    if (hasVerified && !externalAttribution.contains('Verified')) {
      return '$externalAttribution · Verified venue records';
    }
    return externalAttribution;
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[WorldLens/Places] $message');
    }
  }

  @override
  void clearCache() {
    geoapifyRepository?.clearCache();
    fallbackRepository.clearCache();
  }
}
