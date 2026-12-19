import '../models/venue_event.dart';
import '../models/venue_offer.dart';
import '../repositories/event_repository.dart';
import '../repositories/offer_repository.dart';

/// Snapshot of verified events and offers attached to a venue.
class VenueIntelligenceSnapshot {
  const VenueIntelligenceSnapshot({
    this.events = const [],
    this.offers = const [],
    this.providerConnected = false,
  });

  final List<VenueEvent> events;
  final List<VenueOffer> offers;
  final bool providerConnected;
}

/// Repository abstraction for venue intelligence (events and offers).
abstract class VenueIntelligenceRepository {
  Future<VenueIntelligenceSnapshot> fetchForVenue(String venueId);
}

/// Composes [EventRepository] and [OfferRepository] cleanly so Serverpod
/// event and offer backends can be connected independently.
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
