import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../venues/venue_matcher.dart';

/// Public read-only endpoint serving verified WorldLens venue intelligence.
///
/// Returned ratings and reviews are explicitly labeled as **community reviews**
/// and are never presented as institution-verified ratings.
class VenueEndpoint extends Endpoint {
  static const String communityReviewLabel =
      'Community reviews — not institution-verified';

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
    );
  }
}
