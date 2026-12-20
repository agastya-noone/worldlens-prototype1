import '../backend/worldlens_backend_service.dart';
import '../models/community_review.dart';
import '../models/venue_event.dart';
import '../models/venue_offer.dart';
import '../repositories/event_repository.dart';
import '../repositories/offer_repository.dart';

/// Snapshot of verified events, verified offers, and community reviews
/// attached to a venue.
class VenueIntelligenceSnapshot {
  const VenueIntelligenceSnapshot({
    this.events = const [],
    this.offers = const [],
    this.reviewAggregate,
    this.providerConnected = false,
    this.googleRating,
    this.googleReviewCount,
    this.sourcedReviews = const [],
  });

  final List<VenueEvent> events;
  final List<VenueOffer> offers;
  final CommunityReviewAggregate? reviewAggregate;
  final bool providerConnected;
  final double? googleRating;
  final int? googleReviewCount;
  final List<ExternalReview> sourcedReviews;
}

/// Repository abstraction for venue intelligence (events, offers, and reviews).
abstract class VenueIntelligenceRepository {
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId);
}

/// Composes [EventRepository] and [OfferRepository] cleanly so local verified
/// data and backend feeds remain modular.
class CompositeVenueIntelligenceRepository
    implements VenueIntelligenceRepository {
  const CompositeVenueIntelligenceRepository({
    required this.eventRepository,
    required this.offerRepository,
  });

  final EventRepository eventRepository;
  final OfferRepository offerRepository;

  @override
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId) async {
    final results = await Future.wait([
      eventRepository.fetchEventsForVenue(venueId),
      offerRepository.fetchOffersForVenue(venueId),
    ]);
    final eventResult = results[0] as EventQueryResult;
    final offerResult = results[1] as OfferQueryResult;

    return VenueIntelligenceSnapshot(
      events: eventResult.events,
      offers: offerResult.offers,
      providerConnected:
          eventResult.providerConnected || offerResult.providerConnected,
    );
  }
}

/// Composable decorator that attempts a live Serverpod read (strictly capped
/// at 3 seconds inside [backendService]) and silently falls back to
/// [localRepository] on timeout, network, server, or protocol failures.
///
/// Empty remote event/offer lists never erase valid local verified records.
class FallbackVenueIntelligenceRepository
    implements VenueIntelligenceRepository {
  const FallbackVenueIntelligenceRepository({
    required this.localRepository,
    required this.backendService,
  });

  final VenueIntelligenceRepository localRepository;
  final WorldLensBackendService backendService;

  @override
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId) async {
    final localSnapshot = await localRepository.fetchForVenue(venueId);
    final remote = await backendService.fetchIntelligenceWithTimeout(venueId);

    if (remote == null) {
      return localSnapshot;
    }

    // Preserve local verified records when remote returns empty collections,
    // and deduplicate when both contain the same event/offer.
    final mergedEvents = _mergeEvents(localSnapshot.events, remote.events);
    final mergedOffers = _mergeOffers(localSnapshot.offers, remote.offers);

    return VenueIntelligenceSnapshot(
      events: mergedEvents,
      offers: mergedOffers,
      reviewAggregate: remote.reviewAggregate ?? localSnapshot.reviewAggregate,
      providerConnected: true,
      googleRating: remote.googleRating,
      googleReviewCount: remote.googleReviewCount,
      sourcedReviews: remote.sourcedReviews,
    );
  }

  static List<VenueEvent> _mergeEvents(
    List<VenueEvent> local,
    List<VenueEvent> remote,
  ) {
    if (remote.isEmpty) return local;
    final merged = <VenueEvent>[...remote];
    final seen = remote
        .map((e) => '${e.venueId}|${e.title.trim().toLowerCase()}')
        .toSet();
    for (final item in local) {
      final key = '${item.venueId}|${item.title.trim().toLowerCase()}';
      if (seen.add(key)) {
        merged.add(item);
      }
    }
    return merged;
  }

  static List<VenueOffer> _mergeOffers(
    List<VenueOffer> local,
    List<VenueOffer> remote,
  ) {
    if (remote.isEmpty) return local;
    final merged = <VenueOffer>[...remote];
    final seen = remote
        .map((o) => '${o.venueId}|${o.title.trim().toLowerCase()}')
        .toSet();
    for (final item in local) {
      final key = '${item.venueId}|${item.title.trim().toLowerCase()}';
      if (seen.add(key)) {
        merged.add(item);
      }
    }
    return merged;
  }
}

/// Honest default repository returning empty lists with `providerConnected: false`
/// until a real event/offer backend is integrated.
class UnconnectedVenueIntelligenceRepository
    implements VenueIntelligenceRepository {
  const UnconnectedVenueIntelligenceRepository();

  @override
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId) async {
    return const VenueIntelligenceSnapshot(
      events: [],
      offers: [],
      providerConnected: false,
    );
  }
}
