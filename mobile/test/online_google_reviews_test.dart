import 'dart:async';

import 'package:backend_client/backend_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/backend/serverpod_gateway.dart';
import 'package:worldlens/models/online_reviews.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/online_google_reviews_section.dart';

void main() {
  setUp(OnlineGoogleReviewsSection.clearCacheForTesting);

  group('OnlineGoogleReviewsSection UI states', () {
    testWidgets('shows loading, then renders Google rating and review without duplicate calls',
        (WidgetTester tester) async {
      var calls = 0;
      final gate = Completer<OnlineGoogleReviewsResult>();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OnlineGoogleReviewsSection(
                placeIdOrVenueKey: 'ChIJ_demo_1',
                loader: (key) {
                  calls++;
                  expect(key, 'ChIJ_demo_1');
                  return gate.future;
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Online Reviews — Google'), findsOneWidget);
      expect(calls, 1);

      gate.complete(
        const OnlineGoogleReviewsResult(
          status: OnlineReviewsStatus.loaded,
          placeId: 'ChIJ_demo_1',
          rating: 4.5,
          userRatingCount: 420,
          googleMapsUri: 'https://maps.google.com/?cid=1',
          reviews: [
            OnlineGoogleReview(
              authorName: 'Sneha M',
              rating: 5,
              text: 'Great atmosphere and helpful staff.',
              relativePublishTime: '1 week ago',
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('Sneha M'), findsOneWidget);
      expect(find.text('Great atmosphere and helpful staff.'), findsOneWidget);
      expect(find.text('1 week ago'), findsOneWidget);

      // Rebuild does not trigger a second API call.
      await tester.pump();
      expect(calls, 1);
    });

    testWidgets('shows exact empty state when no online reviews exist',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OnlineGoogleReviewsSection(
                placeIdOrVenueKey: 'ChIJ_empty',
                loader: (_) async => const OnlineGoogleReviewsResult(
                  status: OnlineReviewsStatus.empty,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.text('No online reviews available for this place yet.'),
        findsOneWidget,
      );
    });

    testWidgets('shows error state with Retry action',
        (WidgetTester tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OnlineGoogleReviewsSection(
                placeIdOrVenueKey: 'ChIJ_err',
                loader: (_) async {
                  calls++;
                  if (calls == 1) {
                    return const OnlineGoogleReviewsResult(
                      status: OnlineReviewsStatus.error,
                      errorMessage: 'Network error.',
                    );
                  }
                  return const OnlineGoogleReviewsResult(
                    status: OnlineReviewsStatus.empty,
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Network error.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 2);
      expect(
        find.text('No online reviews available for this place yet.'),
        findsOneWidget,
      );
    });

    test('ServerpodGateway.mapOnlineReviewsResponse maps all DTO fields and statuses',
        () {
      final ts = DateTime.utc(2026, 12, 6, 10, 30);
      final dto = api.OnlineReviewsResponse(
        placeId: 'ChIJ_real_99',
        displayName: 'Paradise Biryani',
        rating: 4.3,
        userRatingCount: 840,
        googleMapsUri: 'https://maps.google.com/?cid=99',
        attribution: 'Google Maps',
        status: 'ok',
        reviews: [
          api.OnlineReview(
            authorName: 'Ananya R',
            authorPhotoUrl: 'https://lh3.googleusercontent.com/a/photo',
            authorUri: 'https://maps.google.com/contrib/99',
            rating: 5,
            text: 'Fresh food and quick service.',
            relativePublishTime: '2 weeks ago',
            publishTime: ts,
            googleMapsUri: 'https://maps.google.com/review/99',
          ),
        ],
      );

      final mapped = ServerpodGateway.mapOnlineReviewsResponse(dto);
      expect(mapped.status, OnlineReviewsStatus.loaded);
      expect(mapped.placeId, 'ChIJ_real_99');
      expect(mapped.displayName, 'Paradise Biryani');
      expect(mapped.rating, 4.3);
      expect(mapped.userRatingCount, 840);
      expect(mapped.googleMapsUri, 'https://maps.google.com/?cid=99');
      expect(mapped.attribution, 'Google Maps');
      expect(mapped.reviews.single.authorName, 'Ananya R');
      expect(
        mapped.reviews.single.authorPhotoUrl,
        'https://lh3.googleusercontent.com/a/photo',
      );
      expect(
        mapped.reviews.single.authorUri,
        'https://maps.google.com/contrib/99',
      );
      expect(mapped.reviews.single.rating, 5);
      expect(mapped.reviews.single.text, 'Fresh food and quick service.');
      expect(mapped.reviews.single.relativePublishTime, '2 weeks ago');
      expect(mapped.reviews.single.publishTime, ts);
      expect(
        mapped.reviews.single.googleMapsUri,
        'https://maps.google.com/review/99',
      );

      final emptyDto = api.OnlineReviewsResponse(
        reviews: const [],
        attribution: 'Google Maps',
        status: 'empty',
      );
      expect(
        ServerpodGateway.mapOnlineReviewsResponse(emptyDto).status,
        OnlineReviewsStatus.empty,
      );

      final ambiguousDto = api.OnlineReviewsResponse(
        reviews: const [],
        attribution: 'Google Maps',
        status: 'ambiguous',
        errorMessage: 'Multiple places matched.',
      );
      final ambiguous = ServerpodGateway.mapOnlineReviewsResponse(ambiguousDto);
      expect(ambiguous.status, OnlineReviewsStatus.ambiguous);
      expect(ambiguous.errorMessage, 'Multiple places matched.');
    });
  });
}
