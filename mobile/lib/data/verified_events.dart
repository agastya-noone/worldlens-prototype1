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

  /// Converts an Asia/Kolkata (IST, UTC+05:30) wall-clock timestamp to UTC.
  static DateTime istToUtc(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
    int second = 0,
  ]) {
    return DateTime.utc(year, month, day, hour, minute, second)
        .subtract(const Duration(hours: 5, minutes: 30));
  }

  /// Seeded January 2027 DEMO PREVIEW campus events across all 5 canonical
  /// institutions. Never marked verified and contain no fabricated URLs.
  static final List<VenueEvent> demoPreviewEvents = [
    // 1. CBIT — Chaitanya Bharathi Institute of Technology
    VenueEvent(
      id: 'demo-cyberfest-2027-cbit',
      title: 'CYBERFEST 2027',
      description:
          'A two-day technology festival featuring cybersecurity challenges, Capture The Flag competitions, coding contests, technical workshops, innovation showcases, and interactive technology sessions.',
      venueId: VerifiedVenueCatalog.cbitCanonicalId,
      venueName: 'Chaitanya Bharathi Institute of Technology',
      startTime: istToUtc(2027, 1, 19),
      endTime: istToUtc(2027, 1, 20, 23, 59, 59),
      category: 'Technology / Technical Fest',
      scheduleNotes: const [
        'Jan 19: Inauguration, technical workshops, cybersecurity challenges.',
        'Jan 20: CTF finals, project showcase, closing ceremony.',
      ],
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    VenueEvent(
      id: 'demo-afterhours-exe-2027-cbit',
      title: 'AFTERHOURS.EXE',
      description:
          'An evening campus experience featuring music, performances, creative showcases, interactive activities, and student entertainment.',
      venueId: VerifiedVenueCatalog.cbitCanonicalId,
      venueName: 'Chaitanya Bharathi Institute of Technology',
      startTime: istToUtc(2027, 1, 31, 17, 0),
      endTime: istToUtc(2027, 1, 31, 22, 0),
      timeLabel: '5:00 PM – 10:00 PM IST',
      category: 'Cultural / Entertainment',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    // 2. CMRTC — CMR Technical Campus (preserves verified YUGMORA '26)
    VenueEvent(
      id: 'demo-technova-2027-cmrtc',
      title: 'TECHNOVA 2027',
      description:
          'A campus technology showcase featuring AI projects, robotics demonstrations, hackathon challenges, engineering prototypes, and technical workshops.',
      venueId: VerifiedVenueCatalog.cmrtcCanonicalId,
      venueName: 'CMR Technical Campus',
      startTime: istToUtc(2027, 1, 22),
      endTime: istToUtc(2027, 1, 23, 23, 59, 59),
      category: 'Technology / Innovation',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    VenueEvent(
      id: 'demo-campus-carnival-2027-cmrtc',
      title: 'CAMPUS CARNIVAL 2027',
      description:
          'An evening of student performances, music, creative activities, food experiences, and campus celebrations.',
      venueId: VerifiedVenueCatalog.cmrtcCanonicalId,
      venueName: 'CMR Technical Campus',
      startTime: istToUtc(2027, 1, 30, 16, 0),
      endTime: istToUtc(2027, 1, 30, 21, 0),
      timeLabel: '4:00 PM – 9:00 PM IST',
      category: 'Cultural / Entertainment',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    // 3. VNR VJIET
    VenueEvent(
      id: 'demo-codestorm-2027-vnrvjiet',
      title: 'CODESTORM 2027',
      description:
          'A technical event featuring competitive programming, debugging challenges, coding battles, development workshops, and student project demonstrations.',
      venueId: VerifiedVenueCatalog.vnrVjietCanonicalId,
      venueName: 'VNR Vignana Jyothi Institute of Engineering and Technology',
      startTime: istToUtc(2027, 1, 21, 9, 0),
      endTime: istToUtc(2027, 1, 21, 17, 0),
      timeLabel: '9:00 AM – 5:00 PM IST',
      category: 'Technology / Coding',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    VenueEvent(
      id: 'demo-vnr-cultural-pulse-2027-vnrvjiet',
      title: 'VNR CULTURAL PULSE 2027',
      description:
          'A campus cultural celebration featuring music, dance, artistic performances, creative competitions, and student activities.',
      venueId: VerifiedVenueCatalog.vnrVjietCanonicalId,
      venueName: 'VNR Vignana Jyothi Institute of Engineering and Technology',
      startTime: istToUtc(2027, 1, 29),
      endTime: istToUtc(2027, 1, 30, 23, 59, 59),
      category: 'Cultural / Entertainment',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    // 4. JNTUH
    VenueEvent(
      id: 'demo-innovatex-2027-jntuh',
      title: 'INNOVATEX 2027',
      description:
          'An engineering innovation showcase featuring robotics, AI demonstrations, project exhibitions, technical discussions, and problem-solving challenges.',
      venueId: VerifiedVenueCatalog.jntuhCanonicalId,
      venueName: 'Jawaharlal Nehru Technological University Hyderabad',
      startTime: istToUtc(2027, 1, 23),
      endTime: istToUtc(2027, 1, 24, 23, 59, 59),
      category: 'Technology / Innovation',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    VenueEvent(
      id: 'demo-udbhav-2027-jntuh',
      title: 'UDBHAV 2027',
      description:
          'A student-focused cultural event featuring performances, music, creative competitions, and interactive campus experiences.',
      venueId: VerifiedVenueCatalog.jntuhCanonicalId,
      venueName: 'Jawaharlal Nehru Technological University Hyderabad',
      startTime: istToUtc(2027, 1, 30),
      endTime: istToUtc(2027, 1, 30, 23, 59, 59),
      category: 'Cultural / Student Festival',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    // 5. IIT Bombay
    VenueEvent(
      id: 'demo-futuretech-showcase-2027-iitb',
      title: 'FUTURETECH SHOWCASE 2027',
      description:
          'A demonstration event featuring AI applications, robotics concepts, emerging technology showcases, and student innovation projects.',
      venueId: VerifiedVenueCatalog.iitBombayCanonicalId,
      venueName: 'Indian Institute of Technology Bombay',
      startTime: istToUtc(2027, 1, 16),
      endTime: istToUtc(2027, 1, 17, 23, 59, 59),
      category: 'Technology / Innovation',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
    VenueEvent(
      id: 'demo-creators-meetup-2027-iitb',
      title: "CREATOR'S MEETUP 2027",
      description:
          'A collaborative creator experience focused on technology, entrepreneurship, design, prototypes, and student innovation.',
      venueId: VerifiedVenueCatalog.iitBombayCanonicalId,
      venueName: 'Indian Institute of Technology Bombay',
      startTime: istToUtc(2027, 1, 24),
      endTime: istToUtc(2027, 1, 24, 23, 59, 59),
      category: 'Community / Innovation',
      dataSource: 'DEMO PREVIEW (Seeded Campus Event)',
      isVerified: false,
      isSampleData: true,
    ),
  ];

  static List<VenueEvent> get all => [yugmora26, ...demoPreviewEvents];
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
