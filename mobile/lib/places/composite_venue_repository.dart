import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../data/verified_venues.dart';
import '../models/nearby_place.dart';
import '../repositories/venue_repository.dart';
import 'geo_math.dart';
import 'geoapify_nearby_places_repository.dart';
import 'nearby_places_repository.dart';

/// Multi-provider [VenueRepository] composing and merging:
/// 1. Verified venue registry ([VerifiedVenueCatalog]) — highest priority.
/// 2. Optional dynamic [primaryRepository] (e.g. Google Places Nearby Search
///    served securely through Serverpod, API key never stored in Flutter).
/// 3. Optional [geoapifyRepository].
/// 4. Keyless OpenStreetMap Overpass fallback ([fallbackRepository]).
///
/// Guarantees:
/// - Failure in one provider never erases successful results from another.
/// - Cross-provider deduplication preferring verified & richer metadata.
/// - Strict numeric radius enforcement (`distanceMeters <= radiusMeters`).
/// - Combined provider attribution without fabricating venues.
class CompositeVenueRepository implements VenueRepository {
  CompositeVenueRepository({
    this.primaryRepository,
    this.geoapifyRepository,
    required this.fallbackRepository,
    this.venueCatalog = const VerifiedVenueCatalog(),
    this.dedupeDistanceMeters = 50.0,
    this.maxResults = 120,
  });

  final NearbyPlacesRepository? primaryRepository;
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
    String? category,
    bool forceRefresh = false,
  }) async {
    final collectedPlaces = <NearbyPlace>[];
    final attributions = <String>{};
    var anyProviderSucceeded = false;
    var anyFromCache = false;
    NearbyPlacesException? lastError;

    // 1. Dynamic primary provider (e.g. Serverpod Google Places Nearby Search).
    final primary = primaryRepository;
    if (primary != null) {
      try {
        final primaryResult = await primary.fetchNearby(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          category: category,
          forceRefresh: forceRefresh,
        );
        anyProviderSucceeded = true;
        anyFromCache = anyFromCache || primaryResult.fromCache;
        collectedPlaces.addAll(primaryResult.places);
        if (primaryResult.attribution.isNotEmpty) {
          attributions.add(primaryResult.attribution);
        }
      } on NearbyPlacesException catch (e) {
        lastError = e;
        _debugLog('Primary nearby provider failed (${e.type}); continuing.');
      } catch (_) {
        _debugLog('Primary nearby provider unexpected error; continuing.');
      }
    }

    // 2. Optional Geoapify provider when configured.
    final geoapify = geoapifyRepository;
    if (geoapify != null && geoapify.isConfigured) {
      try {
        final geoResult = await geoapify.fetchNearby(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          category: category,
          forceRefresh: forceRefresh,
        );
        anyProviderSucceeded = true;
        anyFromCache = anyFromCache || geoResult.fromCache;
        collectedPlaces.addAll(geoResult.places);
        attributions.add(GeoapifyNearbyPlacesRepository.attributionText);
      } on NearbyPlacesException catch (e) {
        lastError = e;
        _debugLog('Geoapify failed (${e.type}); falling back to Overpass.');
      } catch (_) {
        _debugLog('Geoapify unexpected error; falling back to Overpass.');
      }
    }

    // 3. Keyless OpenStreetMap Overpass provider (merges with primary or acts
    //    as full fallback if primary failed/returned empty).
    try {
      final fallbackResult = await fallbackRepository.fetchNearby(
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
        category: category,
        forceRefresh: forceRefresh,
      );
      anyProviderSucceeded = true;
      anyFromCache = anyFromCache || fallbackResult.fromCache;
      collectedPlaces.addAll(fallbackResult.places);
      if (fallbackResult.attribution.isNotEmpty) {
        attributions.add(fallbackResult.attribution);
      }
    } on NearbyPlacesException catch (e) {
      lastError = e;
      _debugLog('Fallback Overpass failed (${e.type}).');
    } catch (_) {
      _debugLog('Fallback Overpass unexpected error.');
    }

    if (!anyProviderSucceeded) {
      // Only throw when no verified venues exist in range; otherwise surface
      // genuine verified campus records honestly with attribution.
      final verifiedOnly = venueCatalog.mergeIntoPlaces(
        const [],
        userLatitude: latitude,
        userLongitude: longitude,
        maxRadiusMeters: radiusMeters,
      );
      if (verifiedOnly.isEmpty) {
        throw lastError ??
            const NearbyPlacesException(
              type: NearbyPlacesFailureType.networkUnavailable,
              message: 'Unable to load nearby places right now.',
            );
      }
      return NearbyPlacesResult(
        places: verifiedOnly,
        fetchedAt: DateTime.now(),
        radiusMeters: radiusMeters,
        fromCache: false,
        attribution:
            'Verified WorldLens campus records · Live providers unavailable',
      );
    }

    final deduplicated = deduplicatePlaces(
      collectedPlaces,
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
    final baseAttribution = attributions.isEmpty
        ? 'Data © OpenStreetMap contributors'
        : attributions.join(' · ');
    final attribution =
        hasVerified && !baseAttribution.contains('Verified')
            ? '$baseAttribution · Verified venue records'
            : baseAttribution;

    return NearbyPlacesResult(
      places: capped,
      fetchedAt: DateTime.now(),
      radiusMeters: radiusMeters,
      fromCache: anyFromCache && collectedPlaces.isNotEmpty,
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
      } else if (_richnessScore(candidate) >
          _richnessScore(result[matchIndex])) {
        result[matchIndex] = candidate;
      }
    }
    return result;
  }

  static int _richnessScore(NearbyPlace place) {
    var score = 0;
    if (place.isVerified) score += 10;
    if (place.rating != null) score += 2;
    if (place.description != null) score++;
    if (place.address != null) score++;
    if (place.openingHours != null) score++;
    if (place.website != null) score++;
    if (place.phone != null) score++;
    if (place.cuisine != null) score++;
    if (place.osmType != 'geoapify') score++;
    return score;
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[WorldLens/Places] $message');
    }
  }

  @override
  void clearCache() {
    primaryRepository?.clearCache();
    geoapifyRepository?.clearCache();
    fallbackRepository.clearCache();
  }
}
