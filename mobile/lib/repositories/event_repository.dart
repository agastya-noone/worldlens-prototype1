import '../models/venue_event.dart';

/// Result envelope for backend-supplied venue events.
class EventQueryResult {
  const EventQueryResult({
    this.events = const [],
    this.providerConnected = false,
  });

  final List<VenueEvent> events;
  final bool providerConnected;
}

/// Backend boundary for retrieving verified venue events (future Serverpod).
abstract class EventRepository {
  Future<EventQueryResult> fetchEventsForVenue(String venueId);

  Future<EventQueryResult> fetchNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  });
}

/// Honest unconnected default returning zero events until a backend is wired.
class UnconnectedEventRepository implements EventRepository {
  const UnconnectedEventRepository();

  @override
  Future<EventQueryResult> fetchEventsForVenue(String venueId) async {
    return const EventQueryResult(events: [], providerConnected: false);
  }

  @override
  Future<EventQueryResult> fetchNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  }) async {
    return const EventQueryResult(events: [], providerConnected: false);
  }
}
