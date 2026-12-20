import 'dart:async';
import 'dart:convert';

import 'package:backend_server/src/venues/universal_venue_resolver.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  setUp(GooglePlacesProvider.clearReviewsCacheForTesting);

  group('GooglePlacesProvider online reviews', () {
    test('requests minimal Place Details field mask and maps full OnlineReview DTO',
        () async {
      late http.Request captured;
      final provider = GooglePlacesProvider(
        MockClient((req) async {
          captured = req;
          return http.Response(
            jsonEncode({
              'displayName': {'text': 'Paradise Biryani'},
              'rating': 4.4,
              'userRatingCount': 1250,
              'googleMapsUri': 'https://maps.google.com/?cid=123',
              'reviews': [
                {
                  'rating': 5,
                  'text': {'text': 'Authentic Hyderabadi biryani.'},
                  'relativePublishTimeDescription': '2 weeks ago',
                  'publishTime': '2026-12-06T10:30:00Z',
                  'googleMapsUri': 'https://maps.google.com/review/1',
                  'authorAttribution': {
                    'displayName': 'Rohan K',
                    'photoUri': 'https://lh3.googleusercontent.com/photo.jpg',
                    'uri': 'https://maps.google.com/contrib/1',
                  },
                },
              ],
            }),
            200,
          );
        }),
        'server-key',
      );

      final result = await provider.fetchOnlineReviews('google_places:ChIJ_123');
      expect(captured.url.path, '/v1/places/ChIJ_123');
      expect(
        captured.headers['X-Goog-FieldMask'],
        'displayName,rating,userRatingCount,reviews,googleMapsUri',
      );
      expect(result.status, 'ok');
      expect(result.rating, 4.4);
      expect(result.userRatingCount, 1250);
      expect(result.reviews.single.authorName, 'Rohan K');
      expect(result.reviews.single.rating, 5);
      expect(result.reviews.single.relativePublishTime, '2 weeks ago');
      expect(result.reviews.single.authorPhotoUrl, contains('https://'));

      // Second call hits 15-minute in-memory cache.
      final cached = await provider.fetchOnlineReviews('ChIJ_123');
      expect(cached.reviews.single.authorName, 'Rohan K');
    });

    test('handles missing reviews, missing rating, timeout, and quota errors',
        () async {
      final emptyProvider = GooglePlacesProvider(
        MockClient((_) async => http.Response('{}', 200)),
        'server-key',
      );
      final empty = await emptyProvider.fetchOnlineReviews('ChIJ_empty');
      expect(empty.status, 'empty');
      expect(empty.rating, isNull);
      expect(empty.reviews, isEmpty);

      final quotaProvider = GooglePlacesProvider(
        MockClient((_) async => http.Response('quota exceeded', 429)),
        'server-key',
      );
      final quota = await quotaProvider.fetchOnlineReviews('ChIJ_quota');
      expect(quota.status, 'unavailable');

      final timeoutProvider = GooglePlacesProvider(
        MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 6));
          return http.Response('{}', 200);
        }),
        'server-key',
      );
      final timedOut = await timeoutProvider.fetchOnlineReviews(
        'ChIJ_slow',
        useCache: false,
      );
      expect(timedOut.status, 'error');
    });

    test('rejects ambiguous place resolution rather than picking wrong building',
        () async {
      final provider = GooglePlacesProvider(
        MockClient((_) async => http.Response(
              jsonEncode({
                'places': [
                  {
                    'id': 'place-a',
                    'displayName': {'text': 'CMR Technical Campus'},
                  },
                  {
                    'id': 'place-b',
                    'displayName': {'text': 'CMR Technical Campus Auditorium'},
                  },
                ],
              }),
              200,
            )),
        'server-key',
      );
      final res = await provider.resolveUnambiguousPlaceId(
        'CMR Technical Campus',
        17.59713,
        78.48622,
      );
      expect(res.ambiguous, isTrue);
      expect(res.placeId, isNull);
    });

    test('resolves exact unambiguous single match and returns null for unknown',
        () async {
      final exactProvider = GooglePlacesProvider(
        MockClient((_) async => http.Response(
              jsonEncode({
                'places': [
                  {
                    'id': 'place-cmrtc',
                    'displayName': {'text': 'CMR Technical Campus'},
                  },
                  {
                    'id': 'place-other',
                    'displayName': {'text': 'Unrelated Bakery'},
                  },
                ],
              }),
              200,
            )),
        'server-key',
      );
      final single = await exactProvider.resolveUnambiguousPlaceId(
        'CMR Technical Campus',
        17.59713,
        78.48622,
      );
      expect(single.ambiguous, isFalse);
      expect(single.placeId, 'place-cmrtc');

      final unknownProvider = GooglePlacesProvider(
        MockClient((_) async => http.Response(jsonEncode({'places': []}), 200)),
        'server-key',
      );
      final unknown = await unknownProvider.resolveUnambiguousPlaceId(
        'Nonexistent Venue XYZ',
        17.59713,
        78.48622,
      );
      expect(unknown.ambiguous, isFalse);
      expect(unknown.placeId, isNull);

      final notFoundProvider = GooglePlacesProvider(
        MockClient((_) async => http.Response('Not found', 404)),
        'server-key',
      );
      final notFound = await notFoundProvider.fetchOnlineReviews('ChIJ_missing');
      expect(notFound.status, 'notFound');
    });
  });
}
