import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Idempotent seed utility for WorldLens canonical verified venues and the
/// single organizer-verified event (`YUGMORA '26`).
///
/// Rules:
/// - Safe to execute repeatedly (upserts by canonical `venueKey` / event title).
/// - Never creates duplicate venues or events.
/// - Never overwrites, deletes, or seeds fake community reviews or offers.
/// - Intended to run via a documented seed command or integration test, never
///   inside ordinary endpoint request handlers.
class WorldLensSeed {
  const WorldLensSeed._();

  static const String cbitKey = 'verified:cbit-hyderabad';
  static const String cmrtcKey = 'osm:way:738246507';
  static const String jntuhKey = 'verified:jntuh-hyderabad';
  static const String vnrVjietKey = 'verified:vnrvjiet-hyderabad';
  static const String iitBombayKey = 'verified:iit-bombay';

  static const String demoPreviewSourceType = 'demo_preview';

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

  /// All 10 January 2027 DEMO PREVIEW campus events across the 5 canonical
  /// institutions. Never marked verified and never include fabricated URLs.
  static List<VenueEvent> buildDemoPreviewEvents({DateTime? createdAt}) {
    final now = createdAt ?? DateTime.now().toUtc();
    return <VenueEvent>[
      // 1. CBIT — Chaitanya Bharathi Institute of Technology
      VenueEvent(
        venueKey: cbitKey,
        identityKey: '$cbitKey|demo:cyberfest-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'CYBERFEST 2027',
        description:
            '[Category: Technology / Technical Fest] A two-day technology festival featuring cybersecurity challenges, Capture The Flag competitions, coding contests, technical workshops, innovation showcases, and interactive technology sessions. Schedule: Jan 19 — Inauguration, technical workshops, cybersecurity challenges; Jan 20 — CTF finals, project showcase, closing ceremony.',
        startAt: istToUtc(2027, 1, 19),
        endAt: istToUtc(2027, 1, 20, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      VenueEvent(
        venueKey: cbitKey,
        identityKey: '$cbitKey|demo:afterhours-exe-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'AFTERHOURS.EXE',
        description:
            '[Category: Cultural / Entertainment] An evening campus experience featuring music, performances, creative showcases, interactive activities, and student entertainment. Time: 5:00 PM – 10:00 PM IST.',
        startAt: istToUtc(2027, 1, 31, 17, 0),
        endAt: istToUtc(2027, 1, 31, 22, 0),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      // 2. CMRTC — CMR Technical Campus (preserves verified YUGMORA '26)
      VenueEvent(
        venueKey: cmrtcKey,
        identityKey: '$cmrtcKey|demo:technova-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'TECHNOVA 2027',
        description:
            '[Category: Technology / Innovation] A campus technology showcase featuring AI projects, robotics demonstrations, hackathon challenges, engineering prototypes, and technical workshops.',
        startAt: istToUtc(2027, 1, 22),
        endAt: istToUtc(2027, 1, 23, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      VenueEvent(
        venueKey: cmrtcKey,
        identityKey: '$cmrtcKey|demo:campus-carnival-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'CAMPUS CARNIVAL 2027',
        description:
            '[Category: Cultural / Entertainment] An evening of student performances, music, creative activities, food experiences, and campus celebrations. Time: 4:00 PM – 9:00 PM IST.',
        startAt: istToUtc(2027, 1, 30, 16, 0),
        endAt: istToUtc(2027, 1, 30, 21, 0),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      // 3. VNR VJIET
      VenueEvent(
        venueKey: vnrVjietKey,
        identityKey: '$vnrVjietKey|demo:codestorm-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'CODESTORM 2027',
        description:
            '[Category: Technology / Coding] A technical event featuring competitive programming, debugging challenges, coding battles, development workshops, and student project demonstrations. Time: 9:00 AM – 5:00 PM IST.',
        startAt: istToUtc(2027, 1, 21, 9, 0),
        endAt: istToUtc(2027, 1, 21, 17, 0),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      VenueEvent(
        venueKey: vnrVjietKey,
        identityKey: '$vnrVjietKey|demo:vnr-cultural-pulse-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'VNR CULTURAL PULSE 2027',
        description:
            '[Category: Cultural / Entertainment] A campus cultural celebration featuring music, dance, artistic performances, creative competitions, and student activities.',
        startAt: istToUtc(2027, 1, 29),
        endAt: istToUtc(2027, 1, 30, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      // 4. JNTUH
      VenueEvent(
        venueKey: jntuhKey,
        identityKey: '$jntuhKey|demo:innovatex-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'INNOVATEX 2027',
        description:
            '[Category: Technology / Innovation] An engineering innovation showcase featuring robotics, AI demonstrations, project exhibitions, technical discussions, and problem-solving challenges.',
        startAt: istToUtc(2027, 1, 23),
        endAt: istToUtc(2027, 1, 24, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      VenueEvent(
        venueKey: jntuhKey,
        identityKey: '$jntuhKey|demo:udbhav-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'UDBHAV 2027',
        description:
            '[Category: Cultural / Student Festival] A student-focused cultural event featuring performances, music, creative competitions, and interactive campus experiences.',
        startAt: istToUtc(2027, 1, 30),
        endAt: istToUtc(2027, 1, 30, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      // 5. IIT Bombay
      VenueEvent(
        venueKey: iitBombayKey,
        identityKey: '$iitBombayKey|demo:futuretech-showcase-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: 'FUTURETECH SHOWCASE 2027',
        description:
            '[Category: Technology / Innovation] A demonstration event featuring AI applications, robotics concepts, emerging technology showcases, and student innovation projects.',
        startAt: istToUtc(2027, 1, 16),
        endAt: istToUtc(2027, 1, 17, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
      VenueEvent(
        venueKey: iitBombayKey,
        identityKey: '$iitBombayKey|demo:creators-meetup-2027',
        sourceType: demoPreviewSourceType,
        hasVerifiedDate: false,
        title: "CREATOR'S MEETUP 2027",
        description:
            '[Category: Community / Innovation] A collaborative creator experience focused on technology, entrepreneurship, design, prototypes, and student innovation.',
        startAt: istToUtc(2027, 1, 24),
        endAt: istToUtc(2027, 1, 24, 23, 59, 59),
        sourceUrl: null,
        registrationUrl: null,
        isVerified: false,
        createdAt: now,
      ),
    ];
  }

  static Future<void> run(Session session) async {
    final now = DateTime.now().toUtc();

    final canonicalVenues = <Venue>[
      Venue(
        venueKey: cbitKey,
        canonicalName: 'Chaitanya Bharathi Institute of Technology',
        aliases: [
          'CBIT',
          'Chaitanya Bharathi',
          'Chaitanya Bharathi Institute of Technology',
          'CBIT Hyderabad',
        ],
        category: 'education',
        address: 'Gandipet, Hyderabad, Telangana 500075, India',
        latitude: 17.390614,
        longitude: 78.3181,
        website: 'https://www.cbit.ac.in',
        description:
            'Autonomous engineering institute located at Gandipet, Hyderabad.',
        isVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
      Venue(
        venueKey: cmrtcKey,
        canonicalName: 'CMR Technical Campus',
        aliases: [
          'CMR Technical Campus',
          'CMRTC',
          'CMR College Technical Campus',
          'CMR College Techinical campus',
          'CMR Technical Campus Auditorium',
          "YUGMORA '26",
          'YUGMORA 26',
        ],
        category: 'education',
        address: 'Kandlakoya, Medchal Road, Hyderabad, Telangana',
        latitude: 17.59713,
        longitude: 78.48622,
        website: 'https://cmrtc.ac.in/',
        description:
            'Engineering college campus in Kandlakoya, Hyderabad. Verified campus identity linked with OpenStreetMap way 738246507 and auditorium way 738247041.',
        isVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
      Venue(
        venueKey: jntuhKey,
        canonicalName: 'Jawaharlal Nehru Technological University Hyderabad',
        aliases: [
          'JNTUH',
          'JNTU Hyderabad',
          'Jawaharlal Nehru Technological University Hyderabad',
          'JNTU',
        ],
        category: 'education',
        address: 'Kukatpally, Hyderabad, Telangana 500085, India',
        latitude: 17.49665,
        longitude: 78.39252,
        website: 'https://jntuh.ac.in',
        description:
            'Public technological university campus in Kukatpally, Hyderabad.',
        isVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
      Venue(
        venueKey: vnrVjietKey,
        canonicalName:
            'VNR Vignana Jyothi Institute of Engineering and Technology',
        aliases: [
          'VNR',
          'VNRVJIET',
          'VNR VJIET',
          'Vignana Jyothi Institute of Engineering and Technology',
        ],
        category: 'education',
        address:
            'Vignana Jyothi Nagar, Pragathi Nagar, Nizampet (S.O.), Bachupally, Hyderabad, Telangana 500090, India',
        latitude: 17.5384,
        longitude: 78.3850,
        website: 'https://www.vnrvjiet.ac.in',
        description:
            'Autonomous engineering institute located in Bachupally, Hyderabad.',
        isVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
      Venue(
        venueKey: iitBombayKey,
        canonicalName: 'Indian Institute of Technology Bombay',
        aliases: [
          'IITB',
          'IIT Bombay',
          'Indian Institute of Technology Bombay',
        ],
        category: 'education',
        address: 'Powai, Mumbai, Maharashtra, India',
        latitude: 19.1316,
        longitude: 72.9176,
        website: 'https://www.iitb.ac.in',
        description:
            'Public research university and institute of technology in Powai, Mumbai.',
        isVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final seedVenue in canonicalVenues) {
      final existing = await Venue.db.findFirstRow(
        session,
        where: (t) => t.venueKey.equals(seedVenue.venueKey),
      );
      if (existing == null) {
        await Venue.db.insertRow(session, seedVenue);
      } else {
        final updated = existing.copyWith(
          canonicalName: seedVenue.canonicalName,
          aliases: seedVenue.aliases,
          category: seedVenue.category,
          address: seedVenue.address,
          latitude: seedVenue.latitude,
          longitude: seedVenue.longitude,
          website: seedVenue.website,
          description: seedVenue.description,
          isVerified: seedVenue.isVerified,
          updatedAt: now,
        );
        await Venue.db.updateRow(session, updated);
      }
    }

    // Seed the single organizer-verified event (YUGMORA '26 at CMRTC).
    // No other events, offers, or fake reviews are seeded.
    final yugmoraTitle = "YUGMORA '26";
    final existingEvent = await VenueEvent.db.findFirstRow(
      session,
      where: (t) =>
          t.venueKey.equals(cmrtcKey) & t.title.equals(yugmoraTitle),
    );

    final yugmoraStart = DateTime.utc(2026, 12, 19);
    final yugmoraEnd = DateTime.utc(2026, 12, 20, 23, 59, 59);
    const yugmoraDescription =
        '24-hour national-level hackathon held at CMR Technical Campus, Kandlakoya, Hyderabad.';
    const yugmoraUrl = 'https://www.yugmora.in/';

    const yugmoraIdentityKey = '$cmrtcKey|url:https://www.yugmora.in/';
    if (existingEvent == null) {
      await VenueEvent.db.insertRow(
        session,
        VenueEvent(
          venueKey: cmrtcKey,
          identityKey: yugmoraIdentityKey,
          sourceType: 'verified',
          hasVerifiedDate: true,
          title: yugmoraTitle,
          description: yugmoraDescription,
          startAt: yugmoraStart,
          endAt: yugmoraEnd,
          sourceUrl: yugmoraUrl,
          registrationUrl: yugmoraUrl,
          isVerified: true,
          createdAt: now,
        ),
      );
    } else {
      await VenueEvent.db.updateRow(
        session,
        existingEvent.copyWith(
          identityKey: yugmoraIdentityKey,
          sourceType: 'verified',
          hasVerifiedDate: true,
          description: yugmoraDescription,
          startAt: yugmoraStart,
          endAt: yugmoraEnd,
          sourceUrl: yugmoraUrl,
          registrationUrl: yugmoraUrl,
          isVerified: true,
        ),
      );
    }

    // Idempotently seed the 10 January 2027 DEMO PREVIEW events.
    // Never overwrite verified records and never mark demo events verified.
    for (final demoEvent in buildDemoPreviewEvents(createdAt: now)) {
      final identityKey = demoEvent.identityKey!;
      final existingDemo = await VenueEvent.db.findFirstRow(
        session,
        where: (t) => t.identityKey.equals(identityKey),
      );
      if (existingDemo == null) {
        await VenueEvent.db.insertRow(session, demoEvent);
      } else if (!existingDemo.isVerified &&
          existingDemo.sourceType == demoPreviewSourceType) {
        await VenueEvent.db.updateRow(
          session,
          existingDemo.copyWith(
            title: demoEvent.title,
            description: demoEvent.description,
            startAt: demoEvent.startAt,
            endAt: demoEvent.endAt,
            sourceUrl: null,
            registrationUrl: null,
            hasVerifiedDate: false,
            isVerified: false,
          ),
        );
      }
    }
  }
}
