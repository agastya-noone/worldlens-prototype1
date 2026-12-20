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
  }
}
