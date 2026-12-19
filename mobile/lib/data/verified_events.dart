import '../models/venue_event.dart';
import '../places/geo_math.dart';
import '../repositories/event_repository.dart';
import 'verified_venues.dart';

/// Organizer-verified curated event feed used during development until a live
/// Serverpod + PostgreSQL event ingestion service is deployed.
///
/// Every entry must come from a real published source with an explicit
/// [VenueEvent.dataSource], [VenueEvent.sourceUrl], and `isVerified: true`.
/// No ticket availability, event clock times, registration status, or organizer
/// metadata may be fabricated here.
abstract final class VerifiedEventsData {
  static final VenueEvent yugmora26 = VenueEvent(
    id: 'yugmora-26-cmrtc',
    title: "YUGMORA '26",
    description:
        '24-hour national-level hackathon held at CMR Technical Campus, Kandlakoya, Hyderabad.',
    venueId: VerifiedVenueCatalog.cmrtcCanonicalId,
    venueName: 'CMR Technical Campus, Kandlakoya, Hyderabad',
    // Date-level range published by organizer (Dec 19–20, 2026).
    // No specific clock times are fabricated.
    startTime: DateTime(2026, 12, 19),
    endTime: DateTime(2026, 12, 20, 23, 59, 59),
    category: 'Hackathon',
    sourceUrl: 'https://www.yugmora.in/',
    registrationUrl: 'https://www.yugmora.in/',
    dataSource: 'Official Event Website (yugmora.in)',
    isVerified: true,
    isSampleData: false,
  );

  static List<VenueEvent> get all => [yugmora26];
}

/// Curated verified implementation of [EventRepository] that resolves venue
/// aliases via [VerifiedVenueCatalog] so both the campus (`way:738246507`) and
/// auditorium (`way:738247041`) surface associated campus events.
class VerifiedCuratedEventRepository implements EventRepository {
  VerifiedCuratedEventRepository({
    List<VenueEvent>? events,
    this.venueCatalog = const VerifiedVenueCatalog(),
  }) : _events = events ?? VerifiedEventsData.all;

  final List<VenueEvent> _events;
  final VerifiedVenueCatalog venueCatalog;

  @override
  Future<EventQueryResult> fetchEventsForVenue(String venueId) async {
    final canonicalId = venueCatalog.resolveCanonicalVenueId(venueId);
    final matches = _events.where((event) {
      return event.venueId == venueId ||
          venueCatalog.resolveCanonicalVenueId(event.venueId) == canonicalId;
    }).toList(growable: false);

    return EventQueryResult(
      events: matches,
      providerConnected: true,
    );
  }

  @override
  Future<EventQueryResult> fetchNearbyEvents({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
  }) async {
    final matches = <VenueEvent>[];
    for (final event in _events) {
      final venue = venueCatalog.findById(event.venueId);
      if (venue == null) continue;
      final distance = GeoMath.distanceMeters(
        latitude,
        longitude,
        venue.latitude,
        venue.longitude,
      );
      if (distance <= radiusMeters) {
        matches.add(event);
      }
    }

    return EventQueryResult(
      events: matches,
      providerConnected: true,
    );
  }
}
