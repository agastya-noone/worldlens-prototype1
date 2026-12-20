import 'package:backend_server/src/generated/protocol.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given WorldLens Venue and Review endpoints',
      (sessionBuilder, endpoints) {
    setUp(() async {
      final session = sessionBuilder.build();
      await WorldLensSeed.run(session);
    });

    test(
        'seed is idempotent and yields 5 canonical venues, 1 verified + 10 demo preview events',
        () async {
      final session = sessionBuilder.build();
      await WorldLensSeed.run(session);

      final venues = await Venue.db.find(session);
      final events = await VenueEvent.db.find(session);
      expect(venues.length, 5);
      expect(
        venues.map((v) => v.venueKey).toSet(),
        {
          WorldLensSeed.cbitKey,
          WorldLensSeed.cmrtcKey,
          WorldLensSeed.jntuhKey,
          WorldLensSeed.vnrVjietKey,
          WorldLensSeed.iitBombayKey,
        },
      );
      final verified = events.where((e) => e.isVerified).toList();
      final demo = events
          .where((e) => e.sourceType == WorldLensSeed.demoPreviewSourceType)
          .toList();
      expect(events.length, 11);
      expect(verified.length, 1);
      expect(verified.single.title, "YUGMORA '26");
      expect(verified.single.venueKey, WorldLensSeed.cmrtcKey);
      expect(demo.length, 10);
      expect(demo.every((e) => !e.isVerified), isTrue);
      expect(demo.every((e) => e.sourceUrl == null), isTrue);
      expect(demo.every((e) => e.registrationUrl == null), isTrue);
    });

    test('resolves all four venues by canonical key and case-insensitive alias',
        () async {
      final byKey = await endpoints.venue.resolveVenue(
        sessionBuilder,
        WorldLensSeed.cbitKey,
      );
      expect(byKey.status, 'matched');
      expect(byKey.venue?.venueKey, WorldLensSeed.cbitKey);

      final byAlias = await endpoints.venue.resolveVenue(
        sessionBuilder,
        'cmrtc',
      );
      expect(byAlias.status, 'matched');
      expect(byAlias.venue?.venueKey, WorldLensSeed.cmrtcKey);

      final jntuh = await endpoints.venue.resolveVenue(
        sessionBuilder,
        'jntu hyderabad',
      );
      expect(jntuh.status, 'matched');
      expect(jntuh.venue?.venueKey, WorldLensSeed.jntuhKey);

      final vnr = await endpoints.venue.resolveVenue(
        sessionBuilder,
        'vnr vjiet',
      );
      expect(vnr.status, 'matched');
      expect(vnr.venue?.venueKey, WorldLensSeed.vnrVjietKey);
    });

    test('returns notFound for unknown and ambiguous for competing campuses',
        () async {
      final unknown = await endpoints.venue.resolveVenue(
        sessionBuilder,
        'MAIN GATE PARKING',
      );
      expect(unknown.status, 'notFound');
      expect(unknown.venue, isNull);

      final ambiguous = await endpoints.venue.resolveVenue(
        sessionBuilder,
        'CBIT vs JNTUH',
      );
      expect(ambiguous.status, 'ambiguous');
      expect(ambiguous.venue, isNull);
    });

    test(
        'getIntelligence returns YUGMORA \'26 + 2 demo events for CMRTC and 2 demo events for CBIT',
        () async {
      final cmrtc = await endpoints.venue.getIntelligence(
        sessionBuilder,
        WorldLensSeed.cmrtcKey,
      );
      expect(cmrtc.venue?.venueKey, WorldLensSeed.cmrtcKey);
      expect(cmrtc.events.length, 3);
      expect(cmrtc.events.first.title, "YUGMORA '26");
      expect(cmrtc.events.first.isVerified, isTrue);
      expect(
        cmrtc.events
            .where((e) => e.sourceType == WorldLensSeed.demoPreviewSourceType)
            .map((e) => e.title)
            .toSet(),
        {'TECHNOVA 2027', 'CAMPUS CARNIVAL 2027'},
      );
      expect(cmrtc.offers, isEmpty);
      expect(cmrtc.reviewCount, 0);
      expect(cmrtc.averageRating, isNull);
      expect(cmrtc.reviewLabel.toLowerCase(), contains('community'));

      final cbit = await endpoints.venue.getIntelligence(
        sessionBuilder,
        'CBIT',
      );
      expect(cbit.venue?.venueKey, WorldLensSeed.cbitKey);
      expect(cbit.events.length, 2);
      expect(
        cbit.events.map((e) => e.title).toSet(),
        {'CYBERFEST 2027', 'AFTERHOURS.EXE'},
      );
      expect(
        cbit.events
            .every((e) => e.sourceType == WorldLensSeed.demoPreviewSourceType),
        isTrue,
      );
      expect(cbit.events.every((e) => !e.isVerified), isTrue);
      expect(cbit.offers, isEmpty);
      expect(cbit.reviewCount, 0);
      expect(cbit.averageRating, isNull);
    });

    test('submitReview persists, aggregates average, and deduplicates retries',
        () async {
      final first = await endpoints.review.submitReview(
        sessionBuilder,
        venueKey: WorldLensSeed.cbitKey,
        reviewerName: 'Aarav',
        rating: 5,
        reviewText: 'Great campus labs and library.',
        clientSubmissionId: 'sub-001',
      );
      expect(first.wasDuplicate, isFalse);
      expect(first.aggregate.reviewCount, 1);
      expect(first.aggregate.averageRating, 5.0);

      // Idempotent retry with identical clientSubmissionId must not duplicate.
      final retry = await endpoints.review.submitReview(
        sessionBuilder,
        venueKey: WorldLensSeed.cbitKey,
        reviewerName: 'Aarav',
        rating: 5,
        reviewText: 'Great campus labs and library.',
        clientSubmissionId: 'sub-001',
      );
      expect(retry.wasDuplicate, isTrue);
      expect(retry.aggregate.reviewCount, 1);

      final second = await endpoints.review.submitReview(
        sessionBuilder,
        venueKey: WorldLensSeed.cbitKey,
        reviewerName: 'Priya',
        rating: 3,
        reviewText: 'Crowded during fest week.',
        clientSubmissionId: 'sub-002',
      );
      expect(second.wasDuplicate, isFalse);
      expect(second.aggregate.reviewCount, 2);
      expect(second.aggregate.averageRating, 4.0);

      // Bounded recent review retrieval.
      final limited = await endpoints.review.getReviews(
        sessionBuilder,
        WorldLensSeed.cbitKey,
        1,
      );
      expect(limited.reviewCount, 2);
      expect(limited.averageRating, 4.0);
      expect(limited.reviews.length, 1);
      expect(limited.reviews.single.reviewerName, 'Priya');

      // Re-running seed must preserve community reviews.
      await WorldLensSeed.run(sessionBuilder.build());
      final afterReseed = await endpoints.review.getReviews(
        sessionBuilder,
        WorldLensSeed.cbitKey,
        10,
      );
      expect(afterReseed.reviewCount, 2);
    });

    test('validates rating, empty/oversized fields, and unknown venue',
        () async {
      await expectLater(
        endpoints.review.submitReview(
          sessionBuilder,
          venueKey: WorldLensSeed.cbitKey,
          reviewerName: 'Test',
          rating: 6,
          reviewText: 'Invalid rating.',
          clientSubmissionId: 'bad-rating',
        ),
        throwsA(isA<ArgumentError>()),
      );

      await expectLater(
        endpoints.review.submitReview(
          sessionBuilder,
          venueKey: WorldLensSeed.cbitKey,
          reviewerName: '   ',
          rating: 4,
          reviewText: 'Missing reviewer name.',
          clientSubmissionId: 'empty-name',
        ),
        throwsA(isA<ArgumentError>()),
      );

      await expectLater(
        endpoints.review.submitReview(
          sessionBuilder,
          venueKey: WorldLensSeed.cbitKey,
          reviewerName: 'Test',
          rating: 4,
          reviewText: 'a' * 501,
          clientSubmissionId: 'too-long',
        ),
        throwsA(isA<ArgumentError>()),
      );

      await expectLater(
        endpoints.review.submitReview(
          sessionBuilder,
          venueKey: 'unknown:venue',
          reviewerName: 'Test',
          rating: 4,
          reviewText: 'Should fail.',
          clientSubmissionId: 'missing-venue',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
