import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:http/http.dart' as http;

import '../generated/protocol.dart';
import '../venues/venue_matcher.dart';
import '../venues/universal_venue_resolver.dart';
import '../venues/venue_events_service.dart';

/// Public read-only endpoint serving verified WorldLens venue intelligence.
///
/// Returned ratings and reviews are explicitly labeled as **community reviews**
/// and are never presented as institution-verified ratings.
class VenueEndpoint extends Endpoint {
  static const String communityReviewLabel =
      'Community reviews — not institution-verified';

  Future<VenueResolutionResult> resolveFromOcr(
    Session session,
    String ocrText, {
    double? latitude,
    double? longitude,
  }) async {
    final client = http.Client();
    try {
      final key = serverSecret(
        session.passwords,
        'googlePlacesApiKey',
        'GOOGLE_PLACES_API_KEY',
      );
      return await UniversalVenueResolver(
        google: key == null ? null : GooglePlacesProvider(client, key),
        osm: NominatimProvider(client),
      ).resolve(session, ocrText, latitude: latitude, longitude: longitude);
    } finally {
      client.close();
    }
  }

  /// Fetches real online reviews from Google Places API (New) Place Details.
  ///
  /// Accepts either a Google Place ID (optionally prefixed with
  /// `google_places:`) or a canonical WorldLens venue key. Rejects ambiguous
  /// matches and never stores external review content in PostgreSQL.
  Future<OnlineReviewsResponse> getOnlineReviews(
    Session session,
    String placeId,
  ) async {
    final trimmed = placeId.trim();
    if (trimmed.isEmpty) {
      return OnlineReviewsResponse(
        reviews: const [],
        attribution: 'Google Maps',
        status: 'notFound',
        errorMessage: 'Place identifier is required.',
      );
    }

    final key = serverSecret(
      session.passwords,
      'googlePlacesApiKey',
      'GOOGLE_PLACES_API_KEY',
    );
    if (key == null) {
      return OnlineReviewsResponse(
        reviews: const [],
        attribution: 'Google Maps',
        status: 'unavailable',
        errorMessage: 'Google Places API key is not configured on the server.',
      );
    }

    final client = http.Client();
    try {
      final google = GooglePlacesProvider(client, key);
      String? resolvedPlaceId;

      if (trimmed.startsWith('google_places:')) {
        resolvedPlaceId = trimmed.substring('google_places:'.length).trim();
      } else {
        // Check if this is a canonical venue key mapped to a cached Place ID.
        final venue = await Venue.db.findFirstRow(
          session,
          where: (t) => t.venueKey.equals(trimmed),
        );
        if (venue != null) {
          final cacheKey = 'google-id:${venue.venueKey}';
          final cached = await ExternalVenueCache.db.findFirstRow(
            session,
            where: (t) => t.queryKey.equals(cacheKey),
          );
          resolvedPlaceId = cached?.externalId;

          if (resolvedPlaceId == null) {
            final resolution = await google.resolveUnambiguousPlaceId(
              venue.canonicalName,
              venue.latitude,
              venue.longitude,
            );
            if (resolution.ambiguous) {
              return OnlineReviewsResponse(
                reviews: const [],
                attribution: 'Google Maps',
                status: 'ambiguous',
                errorMessage:
                    'Multiple Google Places match this venue; cannot attach reviews safely.',
              );
            }
            resolvedPlaceId = resolution.placeId;
            if (resolvedPlaceId != null) {
              try {
                await ExternalVenueCache.db.insertRow(
                  session,
                  ExternalVenueCache(
                    queryKey: cacheKey,
                    venueKey: venue.venueKey,
                    provider: 'google_places',
                    externalId: resolvedPlaceId,
                    refreshedAt: DateTime.now().toUtc(),
                  ),
                );
              } catch (_) {
                // Ignore duplicate cache insert races.
              }
            }
          }
        } else if (!trimmed.contains(':')) {
          // Treat bare string without namespace prefix as a raw Google Place ID.
          resolvedPlaceId = trimmed;
        }
      }

      if (resolvedPlaceId == null || resolvedPlaceId.isEmpty) {
        return OnlineReviewsResponse(
          reviews: const [],
          attribution: 'Google Maps',
          status: 'notFound',
          errorMessage: 'No verified Google Place match found for this venue.',
        );
      }

      return await google.fetchOnlineReviews(resolvedPlaceId);
    } finally {
      client.close();
    }
  }

  /// Dynamic nearby place discovery combining server-side Google Places API
  /// (New) Nearby Search with verified PostgreSQL campus records within the
  /// requested radius (up to 50,000 m).
  ///
  /// The Google Places API key stays strictly on the server.
  Future<List<DiscoveredPlace>> searchNearby(
    Session session,
    double latitude,
    double longitude,
    int radiusMeters, {
    String? category,
  }) async {
    final safeRadius = radiusMeters.clamp(100, 50000);
    final normalizedCat = (category ?? 'all').trim().toLowerCase();
    final origin = PlaceCandidate(
      id: 'origin',
      name: 'origin',
      lat: latitude,
      lng: longitude,
      provider: 'gps',
    );

    final merged = <DiscoveredPlace>[];
    final seenIds = <String>{};
    final seenNameCoords = <({String name, double lat, double lng})>[];

    bool isDuplicate(String id, String name, double lat, double lng) {
      if (seenIds.contains(id)) return true;
      final norm = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
      if (norm.isEmpty) return false;
      final candidate = PlaceCandidate(
        id: id,
        name: name,
        lat: lat,
        lng: lng,
        provider: 'check',
      );
      for (final existing in seenNameCoords) {
        if (existing.name != norm) continue;
        final d = candidate.distanceTo(
          PlaceCandidate(
            id: 'e',
            name: existing.name,
            lat: existing.lat,
            lng: existing.lng,
            provider: 'check',
          ),
        );
        if (d <= 50.0) return true;
      }
      return false;
    }

    // 1. Verified PostgreSQL campus records within radius & category.
    var verifiedCount = 0;
    final verifiedRows = await Venue.db.find(session);
    for (final v in verifiedRows) {
      final matchesCategory = normalizedCat == 'all' ||
          v.category.toLowerCase() == normalizedCat;
      if (!matchesCategory) continue;
      final dist = origin.distanceTo(
        PlaceCandidate(
          id: v.venueKey,
          name: v.canonicalName,
          lat: v.latitude,
          lng: v.longitude,
          provider: 'verified',
        ),
      );
      if (dist > safeRadius) continue;

      seenIds.add(v.venueKey);
      seenNameCoords.add((
        name: v.canonicalName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
            .trim(),
        lat: v.latitude,
        lng: v.longitude,
      ));
      merged.add(
        DiscoveredPlace(
          id: v.venueKey,
          name: v.canonicalName,
          category: v.category,
          rawCategoryLabel: v.category == 'education' ? 'College' : v.category,
          latitude: v.latitude,
          longitude: v.longitude,
          address: v.address,
          website: v.website,
          source: 'worldlens_verified',
          isVerified: v.isVerified,
        ),
      );
      verifiedCount++;
    }

    // 2. Dynamic Google Places Nearby Search (server-side API key only).
    var googleCount = 0;
    final key = serverSecret(
      session.passwords,
      'googlePlacesApiKey',
      'GOOGLE_PLACES_API_KEY',
    );
    if (key != null && session.serverpod.runMode != ServerpodRunMode.test) {
      final client = http.Client();
      try {
        final google = GooglePlacesProvider(client, key);
        final dynamicPlaces = await google.searchNearby(
          latitude: latitude,
          longitude: longitude,
          radiusMeters: safeRadius,
          category: normalizedCat,
        );
        for (final p in dynamicPlaces) {
          if (isDuplicate(p.id, p.name, p.latitude, p.longitude)) continue;
          seenIds.add(p.id);
          seenNameCoords.add((
            name: p.name
                .toLowerCase()
                .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
                .trim(),
            lat: p.latitude,
            lng: p.longitude,
          ));
          merged.add(p);
          googleCount++;
        }
      } catch (error) {
        session.log(
          '[WorldLens/Nearby] Google Nearby Search failed: ${error.runtimeType}',
        );
      } finally {
        client.close();
      }
    }

    merged.sort((a, b) {
      final da = origin.distanceTo(
        PlaceCandidate(
          id: a.id,
          name: a.name,
          lat: a.latitude,
          lng: a.longitude,
          provider: a.source,
        ),
      );
      final db = origin.distanceTo(
        PlaceCandidate(
          id: b.id,
          name: b.name,
          lat: b.latitude,
          lng: b.longitude,
          provider: b.source,
        ),
      );
      return da.compareTo(db);
    });

    session.log(
      '[WorldLens/Nearby] lat=${latitude.toStringAsFixed(3)} '
      'lng=${longitude.toStringAsFixed(3)} radius=${safeRadius}m '
      'cat=$normalizedCat verified=$verifiedCount google=$googleCount '
      'total=${merged.length}',
    );
    return merged;
  }

  /// Resolves an OCR-recognized building name or alias to a canonical venue
  /// using normalized, case-insensitive matching with ambiguity rejection.
  Future<VenueResolutionResult> resolveVenue(
    Session session,
    String query,
  ) async {
    final venues = await Venue.db.find(session);
    return BackendVenueMatcher.resolve(query, venues);
  }

  /// Returns an aggregate intelligence snapshot for [venueKeyOrAlias]:
  /// canonical venue, verified events, verified offers, community review count,
  /// community average rating (`null` when zero reviews exist), and recent
  /// community reviews.
  Future<VenueIntelligence> getIntelligence(
    Session session,
    String venueKeyOrAlias,
  ) async {
    final venues = await Venue.db.find(session);
    final resolution = BackendVenueMatcher.resolve(venueKeyOrAlias, venues);
    final venue = resolution.venue;

    if (resolution.status != 'matched' || venue == null) {
      return VenueIntelligence(
        venue: null,
        events: const [],
        offers: const [],
        reviewCount: 0,
        averageRating: null,
        recentReviews: const [],
        reviewLabel: communityReviewLabel,
      );
    }

    unawaited(VenueEventsService.refreshCampus(session, venue.venueKey)
        .catchError((Object error) {
          print('Campus refresh failed for ${venue.venueKey}: $error');
        }));
    final events = <VenueEvent>[];
    final client = http.Client();
    double? googleRating;
    int? googleReviewCount;
    final googleReviews = <SourcedReview>[];
    final eventKey = serverSecret(
      session.passwords,
      'eventsApiKey',
      'EVENTS_API_KEY',
    );
    final eventService = VenueEventsService(
      eventKey == null ? null : eventsProvider(client, eventKey),
    );
    try {
      if (session.serverpod.runMode != ServerpodRunMode.test) {
        await eventService.refresh(session, venue);
      }
      events.addAll(await eventService.cached(session, venue.venueKey));
    } catch (_) {
      // Existing database events remain available when a provider fails.
    }
    try {
      final key = serverSecret(
        session.passwords,
        'googlePlacesApiKey',
        'GOOGLE_PLACES_API_KEY',
      );
      if (key != null && session.serverpod.runMode != ServerpodRunMode.test) {
        final google = GooglePlacesProvider(client, key);
        String? id;
        if (venue.venueKey.startsWith('google_places:')) {
          id = venue.venueKey.substring('google_places:'.length);
        } else {
          final cacheKey = 'google-id:${venue.venueKey}';
          final cached = await ExternalVenueCache.db.findFirstRow(
            session,
            where: (t) => t.queryKey.equals(cacheKey),
          );
          id = cached?.externalId;
          if (id == null) {
            final candidate = await google.search(
              venue.canonicalName,
              null,
              null,
            );
            id = candidate?.id;
            if (id != null) {
              try {
                await ExternalVenueCache.db.insertRow(
                  session,
                  ExternalVenueCache(
                    queryKey: cacheKey,
                    venueKey: venue.venueKey,
                    provider: 'google_places',
                    externalId: id,
                    refreshedAt: DateTime.now().toUtc(),
                  ),
                );
              } catch (_) {}
            }
          }
        }
        if (id != null) {
          final details = await google.details(id);
          googleRating = details?.rating;
          googleReviewCount = details?.count;
          if (details != null) googleReviews.addAll(details.reviews);
        }
      }
    } catch (_) {
      // Community reviews remain available without Google.
    } finally {
      client.close();
    }
    events.addAll(await VenueEvent.db.find(
      session, where: (t) => t.venueKey.equals(venue.venueKey),
    ));
    // Keep verified events pinned ahead of scraped notices.
    events.sort((a, b) {
      if (a.isVerified != b.isVerified) {
        return a.isVerified ? -1 : 1;
      }
      return a.startAt.compareTo(b.startAt);
    });

    final offers = await VenueOffer.db.find(
      session,
      where: (t) =>
          t.venueKey.equals(venue.venueKey) & t.isVerified.equals(true),
      orderBy: (t) => t.validUntil.asc(),
    );

    final allReviews = await VenueReview.db.find(
      session,
      where: (t) => t.venueKey.equals(venue.venueKey),
      orderBy: (t) => t.createdAt.desc(),
    );

    final reviewCount = allReviews.length;
    final double? averageRating = reviewCount == 0
        ? null
        : allReviews.fold<int>(0, (sum, r) => sum + r.rating) / reviewCount;

    return VenueIntelligence(
      venue: venue,
      events: events,
      offers: offers,
      reviewCount: reviewCount,
      averageRating: averageRating,
      recentReviews: allReviews.take(10).toList(growable: false),
      reviewLabel: communityReviewLabel,
      googleRating: googleRating,
      googleReviewCount: googleReviewCount,
      sourcedReviews: [
        ...googleReviews,
        for (final r in allReviews.take(10))
          SourcedReview(
            source: 'worldlens_community',
            author: r.reviewerName,
            rating: r.rating,
            text: r.reviewText,
          ),
      ],
    );
  }
}

