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

    // Return both organizer-verified events and scraped official-site notices
    // stored in PostgreSQL (never scrapes live inside getIntelligence()).
    final events = await VenueEvent.db.find(
      session,
      where: (t) => t.venueKey.equals(venue.venueKey),
      orderBy: (t) => t.startAt.asc(),
    );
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
      eventKey == null ? null : TicketmasterEventsProvider(client, eventKey),
    );
    try {
      if (session.serverpod.runMode != ServerpodRunMode.test) {
        await eventService.refresh(session, venue);
      }
      events
        ..clear()
        ..addAll(
          await VenueEvent.db.find(
            session,
            where: (t) => t.venueKey.equals(venue.venueKey),
            orderBy: (t) => t.startAt.asc(),
          ),
        );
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
