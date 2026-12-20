import 'dart:convert';

import 'package:backend_server/src/venues/universal_venue_resolver.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('normalizes UI noise and rejects generic input', () {
    expect(OcrQuery.searchText('Camera\nIIT Bombay\nScan'), 'iit bombay');
    expect(OcrQuery.plausible('12345'), isFalse);
  });

  test('Google uses a soft bias and accepts a remote text match', () async {
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map;
      expect(body['locationBias'], isNotNull);
      expect(body.containsKey('locationRestriction'), isFalse);
      return http.Response(
        jsonEncode({
          'places': [
            {
              'id': 'remote',
              'displayName': {'text': 'IIT Bombay'},
              'location': {'latitude': 19.13, 'longitude': 72.91},
            },
          ],
        }),
        200,
      );
    });
    final place = await GooglePlacesProvider(
      client,
      'test',
    ).search('IIT Bombay', 17.4, 78.5);
    expect(place?.id, 'remote');
    client.close();
  });
}
