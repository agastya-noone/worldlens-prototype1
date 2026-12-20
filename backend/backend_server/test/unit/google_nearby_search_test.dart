import 'dart:convert';

import 'package:backend_server/src/venues/universal_venue_resolver.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  setUp(GooglePlacesProvider.clearNearbyCacheForTesting);

  group('GooglePlacesProvider.searchNearby', () {
    test('posts to places:searchNearby with 50000m radius, GPS center, explicit field mask, and filters outside-radius results',
        () async {
      late http.Request captured;
      final provider = GooglePlacesProvider(
        MockClient((req) async {
          captured = req;
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'id': 'place-rest-1',
                  'displayName': {'text': 'Spice Courtyard'},
                  'location': {'latitude': 17.5990, 'longitude': 78.4870},
                  'formattedAddress': 'Medchal Road, Hyderabad',
                  'primaryType': 'restaurant',
                  'types': ['restaurant', 'food'],
                  'rating': 4.4,
                  'userRatingCount': 210,
                  'websiteUri': 'https://spice.example.com',
                  'googleMapsUri': 'https://maps.google.com/?cid=1',
                },
                {
                  'id': 'place-far-2',
                  'displayName': {'text': 'Too Far Restaurant'},
                  // ~111 km north — outside 50 km radius.
                  'location': {'latitude': 18.5971, 'longitude': 78.4862},
                  'primaryType': 'restaurant',
                  'types': ['restaurant'],
                },
              ],
            }),
            200,
          );
        }),
        'server-side-test-key',
      );

      final results = await provider.searchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 50000,
        category: 'restaurant',
      );

      expect(
        captured.url.toString(),
        'https://places.googleapis.com/v1/places:searchNearby',
      );
      expect(captured.method, 'POST');
      final fieldMask = captured.headers['X-Goog-FieldMask'] ?? '';
      expect(fieldMask, isNotEmpty);
      expect(fieldMask.contains('*'), isFalse);

      final payload = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(
        payload['locationRestriction']['circle']['radius'],
        50000.0,
      );
      expect(
        payload['locationRestriction']['circle']['center']['latitude'],
        17.59713,
      );
      expect(payload['includedTypes'], contains('restaurant'));

      expect(results.length, 1);
      expect(results.single.name, 'Spice Courtyard');
      expect(results.single.category, 'restaurant');
      expect(results.single.rating, 4.4);
      expect(results.single.userRatingCount, 210);
    });

    test('never caches provider failure responses', () async {
      var calls = 0;
      final provider = GooglePlacesProvider(
        MockClient((_) async {
          calls++;
          if (calls == 1) {
            return http.Response('error', 500);
          }
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'id': 'cafe-1',
                  'displayName': {'text': 'Roast Lab'},
                  'location': {'latitude': 17.5980, 'longitude': 78.4865},
                  'primaryType': 'cafe',
                  'types': ['cafe'],
                },
              ],
            }),
            200,
          );
        }),
        'server-side-test-key',
      );

      await expectLater(
        provider.searchNearby(
          latitude: 17.59713,
          longitude: 78.48622,
          radiusMeters: 5000,
          category: 'cafe',
        ),
        throwsA(isA<StateError>()),
      );

      final retry = await provider.searchNearby(
        latitude: 17.59713,
        longitude: 78.48622,
        radiusMeters: 5000,
        category: 'cafe',
      );
      expect(calls, 2);
      expect(retry.single.name, 'Roast Lab');
    });

    test('education types use valid Google Table A values', () {
      final types = GooglePlacesProvider.googleTypesForCategory('education');
      expect(types, contains('university'));
      expect(types, contains('school'));
      expect(types, isNot(contains('college')));
    });
  });
}
