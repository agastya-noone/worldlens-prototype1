import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:worldlens/backend/worldlens_backend_service.dart';
import 'package:worldlens/config/worldlens_config.dart';
import 'package:worldlens/data/verified_events.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/community_review.dart';
import 'package:worldlens/places/venue_intelligence_repository.dart';
import 'package:worldlens/repositories/offer_repository.dart';
import 'package:worldlens/screens/venue_details_screen.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/community_reviews_section.dart';

class _FakeBackendGateway implements WorldLensBackendGateway {
  _FakeBackendGateway({
    this.warmupHandler,
    this.intelligenceHandler,
    this.submitHandler,
  });

  @override
  final bool isConnected = true;

  final Future<void> Function()? warmupHandler;
  final Future<RemoteVenueIntelligencePayload?> Function(String key)?
  intelligenceHandler;
  final Future<ReviewSubmitOutcome> Function({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  })?
  submitHandler;

  final List<String> submittedIds = [];
  int warmupCalls = 0;

  @override
  Future<void> warmup() async {
    warmupCalls++;
    if (warmupHandler != null) {
      await warmupHandler!();
    }
  }

  @override
  Future<RemoteVenueIntelligencePayload?> fetchIntelligence(
    String venueKeyOrAlias,
  ) async {
    if (intelligenceHandler != null) {
      return intelligenceHandler!(venueKeyOrAlias);
    }
    return null;
  }

  @override
  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey) async {
    return const LiveEventSyncOutcome(
      succeeded: true,
      eventsAdded: 1,
      eventsUpdated: 0,
    );
  }

  @override
  Future<ReviewSubmitOutcome> submitReview({
    required String venueKey,
    required String reviewerName,
    required int rating,
    required String reviewText,
    required String clientSubmissionId,
  }) async {
    submittedIds.add(clientSubmissionId);
    if (submitHandler != null) {
      return submitHandler!(
        venueKey: venueKey,
        reviewerName: reviewerName,
        rating: rating,
        reviewText: reviewText,
        clientSubmissionId: clientSubmissionId,
      );
    }
    return ReviewSubmitOutcome(
      review: CommunityReview(
        venueKey: venueKey,
        reviewerName: reviewerName,
        rating: rating,
        reviewText: reviewText,
        clientSubmissionId: clientSubmissionId,
        createdAt: DateTime.utc(2026, 12, 20),
        isPendingSync: true,
      ),
      published: false,
      errorMessage: ReviewSubmitOutcome.pendingSyncLabel,
    );
  }

  @override
  Future<CommunityReviewAggregate?> fetchReviews(
    String venueKey, {
    int limit = 20,
  }) async {
    return null;
  }

  @override
  void dispose() {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 3 Serverpod backend integration & fallback', () {
    test('1. uses production Serverpod Cloud endpoint URL by default', () {
      expect(
        WorldLensConfig.serverpodApiUrl,
        'https://worldlens-backend.api.serverpod.space/',
      );
      expect(WorldLensConfig.backendReadTimeout, const Duration(seconds: 3));
    });

    test(
      '2 & 3. warmup runs non-blocking and swallows errors safely',
      () async {
        final gate = Completer<void>();
        final gateway = _FakeBackendGateway(
          warmupHandler: () async {
            await gate.future;
            throw Exception('Cold start failed');
          },
        );
        final service = WorldLensBackendService(gateway: gateway);
        addTearDown(service.dispose);

        // Returns immediately without blocking UI startup.
        service.startWarmupInBackground();
        service.startWarmupInBackground(); // Duplicate ignored.
        expect(service.warmupStarted, isTrue);
        expect(gateway.warmupCalls, 1);

        gate.complete();
        await Future<void>.delayed(Duration.zero);
        expect(service.isReady, isFalse);
      },
    );

    test(
      '4. returns live remote venue intelligence and reviews on success',
      () async {
        final gateway = _FakeBackendGateway(
          intelligenceHandler: (key) async => RemoteVenueIntelligencePayload(
            venueKey: key,
            reviewAggregate: CommunityReviewAggregate(
              venueKey: key,
              reviewCount: 2,
              averageRating: 4.5,
              reviews: [
                CommunityReview(
                  id: 1,
                  venueKey: key,
                  reviewerName: 'Kiran',
                  rating: 5,
                  reviewText: 'Awesome campus.',
                  clientSubmissionId: 'id-1',
                  createdAt: DateTime.utc(2026, 12, 20),
                ),
              ],
            ),
          ),
        );
        final service = WorldLensBackendService(gateway: gateway);
        addTearDown(service.dispose);

        final repo = FallbackVenueIntelligenceRepository(
          localRepository: CompositeVenueIntelligenceRepository(
            eventRepository: VerifiedCuratedEventRepository(),
            offerRepository: const UnconnectedOfferRepository(),
          ),
          backendService: service,
        );

        final snap = await repo.fetchForVenue(
          VerifiedVenueCatalog.cmrtcCanonicalId,
        );
        expect(snap.providerConnected, isTrue);
        expect(snap.reviewAggregate?.reviewCount, 2);
        expect(snap.reviewAggregate?.averageRating, 4.5);
        // 9. Empty remote events preserve local verified YUGMORA '26 alongside demo preview events!
        final yugmora = snap.events.singleWhere(
          (e) => e.id == VerifiedEventsData.yugmora26.id,
        );
        expect(yugmora.title, "YUGMORA '26");
        expect(yugmora.isVerified, isTrue);
        expect(yugmora.sourceUrl, 'https://www.yugmora.in/');
        expect(snap.events.where((e) => e.isDemoPreview).length, 2);
      },
    );

    test(
      '5. strict timeout falls back cleanly to local verified data',
      () async {
        final gateway = _FakeBackendGateway(
          intelligenceHandler: (key) async {
            await Future<void>.delayed(const Duration(milliseconds: 250));
            return RemoteVenueIntelligencePayload(venueKey: key);
          },
        );
        final service = WorldLensBackendService(
          gateway: gateway,
          readTimeout: const Duration(milliseconds: 30),
        );
        addTearDown(service.dispose);

        final repo = FallbackVenueIntelligenceRepository(
          localRepository: CompositeVenueIntelligenceRepository(
            eventRepository: VerifiedCuratedEventRepository(),
            offerRepository: const UnconnectedOfferRepository(),
          ),
          backendService: service,
        );

        final snap = await repo.fetchForVenue(
          VerifiedVenueCatalog.cmrtcCanonicalId,
        );
        final yugmora = snap.events.singleWhere(
          (e) => e.id == VerifiedEventsData.yugmora26.id,
        );
        expect(yugmora.title, "YUGMORA '26");
        expect(yugmora.isVerified, isTrue);
        expect(yugmora.sourceUrl, 'https://www.yugmora.in/');
        expect(snap.events.where((e) => e.isDemoPreview).length, 2);
        expect(snap.reviewAggregate, isNull);
      },
    );

    test(
      '6, 7 & 8. network, server, and protocol errors fall back silently',
      () async {
        for (final err in <Object>[
          Exception('Network offline'),
          StateError('HTTP 500'),
          const FormatException('Bad protocol payload'),
        ]) {
          final gateway = _FakeBackendGateway(
            intelligenceHandler: (_) async => throw err,
          );
          final service = WorldLensBackendService(gateway: gateway);
          final repo = FallbackVenueIntelligenceRepository(
            localRepository: CompositeVenueIntelligenceRepository(
              eventRepository: VerifiedCuratedEventRepository(),
              offerRepository: const UnconnectedOfferRepository(),
            ),
            backendService: service,
          );

          final snap = await repo.fetchForVenue(
            VerifiedVenueCatalog.cmrtcCanonicalId,
          );
          final yugmora = snap.events.singleWhere(
            (e) => e.id == VerifiedEventsData.yugmora26.id,
          );
          expect(yugmora.title, "YUGMORA '26");
          expect(yugmora.isVerified, isTrue);
          expect(yugmora.sourceUrl, 'https://www.yugmora.in/');
          expect(snap.events.where((e) => e.isDemoPreview).length, 2);
          service.dispose();
        }
      },
    );

    test('13, 14, 15, 16 & 17. failed review stays pending and retry reuses exact clientSubmissionId', () async {
      var failNext = true;
      final publishedIds = <String>{};
      final gateway = _FakeBackendGateway(
        submitHandler:
            ({
              required String venueKey,
              required String reviewerName,
              required int rating,
              required String reviewText,
              required String clientSubmissionId,
            }) async {
              if (failNext) {
                throw Exception('Offline');
              }
              publishedIds.add(clientSubmissionId);
              return ReviewSubmitOutcome(
                review: CommunityReview(
                  id: 7,
                  venueKey: venueKey,
                  reviewerName: reviewerName,
                  rating: rating,
                  reviewText: reviewText,
                  clientSubmissionId: clientSubmissionId,
                  createdAt: DateTime.utc(2026, 12, 20),
                  isPendingSync: false,
                ),
                published: true,
                aggregate: CommunityReviewAggregate(
                  venueKey: venueKey,
                  reviewCount: publishedIds.length,
                  averageRating: rating.toDouble(),
                ),
              );
            },
      );
      final service = WorldLensBackendService(gateway: gateway);
      addTearDown(service.dispose);

      final submissionId = service.generateClientSubmissionId();
      final failed = await service.submitReview(
        venueKey: VerifiedVenueCatalog.cbitCanonicalId,
        reviewerName: 'Ananya',
        rating: 4,
        reviewText: 'Clean auditorium.',
        clientSubmissionId: submissionId,
      );
      expect(failed.published, isFalse);
      expect(failed.errorMessage, 'Pending sync — not yet published');

      final pendingList = await service.pendingQueue.forVenue(
        VerifiedVenueCatalog.cbitCanonicalId,
      );
      expect(pendingList.single.clientSubmissionId, submissionId);
      expect(pendingList.single.isPendingSync, isTrue);

      // Retry reuses the exact same submission ID and clears pending queue.
      failNext = false;
      final retried = await service.retryPendingReview(pendingList.single);
      expect(retried.published, isTrue);
      expect(gateway.submittedIds, [submissionId, submissionId]);
      expect(publishedIds.length, 1);

      final afterRetry = await service.pendingQueue.forVenue(
        VerifiedVenueCatalog.cbitCanonicalId,
      );
      expect(afterRetry, isEmpty);
    });

    testWidgets(
      '18. CommunityReviewsSection shows honest empty state and real data',
      (WidgetTester tester) async {
        final service = WorldLensBackendService();
        addTearDown(service.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: WorldLensTheme.dark,
            home: Scaffold(
              body: SingleChildScrollView(
                child: CommunityReviewsSection(
                  venueKey: VerifiedVenueCatalog.cbitCanonicalId,
                  backendService: service,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('WorldLens Community Reviews'), findsOneWidget);
        expect(find.text('No community reviews yet'), findsOneWidget);
        expect(find.textContaining('/ 5'), findsNothing);
      },
    );

    test('syncVenueEventsWithTimeout caps live scrape sync safely', () async {
      final slowGateway = _SlowSyncGateway();
      final service = WorldLensBackendService(gateway: slowGateway);
      addTearDown(service.dispose);

      final outcome = await service.syncVenueEventsWithTimeout(
        VerifiedVenueCatalog.cbitCanonicalId,
        timeout: const Duration(milliseconds: 25),
      );
      expect(outcome.succeeded, isFalse);
      expect(outcome.message, contains('timed out'));
    });

    testWidgets(
      'VenueDetailsScreen shows sync error message and keeps YUGMORA \'26 visible',
      (WidgetTester tester) async {
        final failingSyncService = WorldLensBackendService(
          gateway: _FailingSyncGateway(),
        );
        addTearDown(failingSyncService.dispose);

        final place = VerifiedVenueCatalog.cmrTechnicalCampus.toNearbyPlace(
          userLatitude: 17.59713,
          userLongitude: 78.48622,
        );
        final intelRepo = CompositeVenueIntelligenceRepository(
          eventRepository: VerifiedCuratedEventRepository(),
          offerRepository: const UnconnectedOfferRepository(),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: WorldLensTheme.dark,
            home: VenueDetailsScreen(
              place: place,
              intelligenceRepository: intelRepo,
              backendService: failingSyncService,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text("YUGMORA '26"), findsOneWidget);
        expect(find.text('Refresh Live Events'), findsOneWidget);

        await tester.ensureVisible(find.text('Refresh Live Events'));
        await tester.tap(find.text('Refresh Live Events'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.textContaining('Could not sync'), findsOneWidget);
        expect(find.text("YUGMORA '26"), findsOneWidget);
      },
    );
  });
}

class _FailingSyncGateway extends _FakeBackendGateway {
  @override
  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey) async {
    return const LiveEventSyncOutcome(
      succeeded: false,
      message: 'Could not sync live events — showing local records.',
    );
  }
}

class _SlowSyncGateway extends _FakeBackendGateway {
  @override
  Future<LiveEventSyncOutcome> syncVenueEvents(String venueKey) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const LiveEventSyncOutcome(succeeded: true, eventsAdded: 2);
  }
}
