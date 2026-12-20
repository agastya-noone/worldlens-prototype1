import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_events.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/models/venue_event.dart';
import 'package:worldlens/places/venue_intelligence_repository.dart';
import 'package:worldlens/repositories/offer_repository.dart';
import 'package:worldlens/screens/venue_details_screen.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/camera_recognized_venue_card.dart';
import 'package:worldlens/widgets/verified_event_card.dart';

void main() {
  group('Campus demo preview events dataset', () {
    test('preserves verified YUGMORA \'26 and adds 10 DEMO PREVIEW events', () {
      final all = VerifiedEventsData.all;
      expect(all.length, 11);

      final yugmora = VerifiedEventsData.yugmora26;
      expect(yugmora.title, "YUGMORA '26");
      expect(yugmora.isVerified, isTrue);
      expect(yugmora.isSampleData, isFalse);
      expect(yugmora.isDemoPreview, isFalse);

      final demo = VerifiedEventsData.demoPreviewEvents;
      expect(demo.length, 10);
      for (final event in demo) {
        expect(event.isDemoPreview, isTrue);
        expect(event.isVerified, isFalse);
        expect(event.isSampleData, isTrue);
        expect(event.sourceUrl, isNull);
        expect(event.registrationUrl, isNull);
      }
    });

    test('formats multi-day and single-day IST dates accurately', () {
      final cyberfest = VerifiedEventsData.demoPreviewEvents
          .firstWhere((e) => e.title == 'CYBERFEST 2027');
      final afterhours = VerifiedEventsData.demoPreviewEvents
          .firstWhere((e) => e.title == 'AFTERHOURS.EXE');
      final futuretech = VerifiedEventsData.demoPreviewEvents
          .firstWhere((e) => e.title == 'FUTURETECH SHOWCASE 2027');

      expect(
        VerifiedEventCard.formatDateRange(
          cyberfest.startTime,
          cyberfest.endTime,
        ),
        'Jan 19–20, 2027',
      );
      expect(
        VerifiedEventCard.formatDateRange(
          afterhours.startTime,
          afterhours.endTime,
        ),
        'Jan 31, 2027',
      );
      expect(
        VerifiedEventCard.formatDateRange(
          futuretech.startTime,
          futuretech.endTime,
        ),
        'Jan 16–17, 2027',
      );

      expect(
        cyberfest.statusAt(VerifiedEventsData.istToUtc(2027, 1, 18, 23, 0)),
        EventStatus.upcoming,
      );
      expect(
        cyberfest.statusAt(VerifiedEventsData.istToUtc(2027, 1, 19, 10, 0)),
        EventStatus.active,
      );
      expect(
        cyberfest.statusAt(VerifiedEventsData.istToUtc(2027, 1, 21, 0, 1)),
        EventStatus.ended,
      );
    });

    testWidgets(
      'CameraRecognizedVenueCard for CBIT shows CYBERFEST 2027, AFTERHOURS.EXE, DEMO PREVIEW, and View All Events',
      (WidgetTester tester) async {
        final intelRepo = CompositeVenueIntelligenceRepository(
          eventRepository: VerifiedCuratedEventRepository(),
          offerRepository: const UnconnectedOfferRepository(),
        );
        final match = SignageRecognitionResult(
          venue: VerifiedVenueCatalog.cbit,
          matchedAlias: 'CBIT',
          rawTextSnippet: 'CBIT',
          confidence: 0.96,
          distanceMeters: 42,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: WorldLensTheme.dark,
            home: Scaffold(
              body: CameraRecognizedVenueCard(
                result: match,
                intelligenceRepository: intelRepo,
                onViewDetails: () {},
                onClear: () {},
                onRescan: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('CYBERFEST 2027'), findsOneWidget);
        expect(find.text('AFTERHOURS.EXE'), findsOneWidget);
        expect(find.text('DEMO PREVIEW'), findsWidgets);
        expect(find.text('View All Events (2)'), findsOneWidget);
      },
    );

    testWidgets(
      'VenueDetailsScreen renders multiple CBIT demo events with expandable schedule and honest registration notice',
      (WidgetTester tester) async {
        final intelRepo = CompositeVenueIntelligenceRepository(
          eventRepository: VerifiedCuratedEventRepository(),
          offerRepository: const UnconnectedOfferRepository(),
        );
        final cbitPlace = VerifiedVenueCatalog.cbit.toNearbyPlace(
          userLatitude: 17.390614,
          userLongitude: 78.3181,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: WorldLensTheme.dark,
            home: VenueDetailsScreen(
              place: cbitPlace,
              intelligenceRepository: intelRepo,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('CYBERFEST 2027'), findsOneWidget);
        expect(find.text('AFTERHOURS.EXE'), findsOneWidget);
        expect(find.text('DEMO PREVIEW'), findsWidgets);

        await tester.ensureVisible(find.text('CYBERFEST 2027'));
        await tester.tap(find.text('CYBERFEST 2027'));
        await tester.pumpAndSettle();

        expect(
          find.text('Registration details unavailable in demo'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Inauguration, technical workshops'),
          findsOneWidget,
        );
      },
    );
  });
}
