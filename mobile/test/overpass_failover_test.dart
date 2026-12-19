import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/places/overpass_nearby_places_repository.dart';

String _sampleResponse(String name) => jsonEncode({
      'elements': [
        {
          'type': 'node',
          'id': 1,
          'lat': 17.6305,
          'lon': 78.4810,
          'tags': {'name': name, 'amenity': 'cafe'},
        },
      ],
    });

void main() {
  final primary = Uri.parse('https://primary.example/api/interpreter');
  final backup = Uri.parse('https://backup.example/api/interpreter');

  group('OverpassNearbyPlacesRepository failover & coalescing', () {
    test('primary endpoint success calls only primary endpoint', () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          return http.Response(_sampleResponse('Primary Cafe'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example']);
      expect(result.places.single.name, 'Primary Cafe');
      expect(result.fromCache, isFalse);
    });

    test('primary timeout falls back to secondary endpoint sequentially',
        () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url == primary) {
            throw TimeoutException('Primary timed out');
          }
          return http.Response(_sampleResponse('Backup Roastery'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example', 'backup.example']);
      expect(result.places.single.name, 'Backup Roastery');
    });

    test('all endpoints failing throws the last structured failure', () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url == primary) {
            throw TimeoutException('Primary slow');
          }
          throw const SocketException('Backup offline');
        }),
      );
      addTearDown(repo.dispose);

      await expectLater(
        repo.fetchNearby(latitude: 17.6300, longitude: 78.4810),
        throwsA(
          isA<NearbyPlacesException>().having(
            (e) => e.type,
            'type',
            NearbyPlacesFailureType.networkUnavailable,
          ),
        ),
      );
      expect(requestedHosts, ['primary.example', 'backup.example']);
    });

    test('empty valid response returns empty without invoking fallback',
        () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          return http.Response(jsonEncode({'elements': []}), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example']);
      expect(result.places, isEmpty);
    });

    test('malformed 200 response fails over to next endpoint and succeeds',
        () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url == primary) {
            return http.Response(
              '<html>not json</html>',
              200,
              headers: {'content-type': 'text/html'},
            );
          }
          return http.Response(_sampleResponse('Third Mirror Cafe'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example', 'backup.example']);
      expect(result.places.single.name, 'Third Mirror Cafe');
    });

    test('malformed 200 on all endpoints throws malformedResponse', () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          return http.Response('<html>not json</html>', 200);
        }),
      );
      addTearDown(repo.dispose);

      await expectLater(
        repo.fetchNearby(latitude: 17.6300, longitude: 78.4810),
        throwsA(
          isA<NearbyPlacesException>().having(
            (e) => e.type,
            'type',
            NearbyPlacesFailureType.malformedResponse,
          ),
        ),
      );
      expect(requestedHosts, ['primary.example', 'backup.example']);
    });

    test('HTTP 200 Overpass remark timeout triggers fallback', () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url == primary) {
            return http.Response(
              jsonEncode({
                'version': 0.6,
                'remark':
                    'runtime error: Query timed out in "around" at line 3 after 10 seconds.',
                'elements': [],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(_sampleResponse('Fallback Bakery'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example', 'backup.example']);
      expect(result.places.single.name, 'Fallback Bakery');
    });

    test('HTTP 200 Overpass remark runtime error without elements fails over',
        () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          if (request.url == primary) {
            return http.Response(
              jsonEncode({
                'version': 0.6,
                'remark': 'runtime error: open64: 0 Success /osm3s_v0.7.62',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(_sampleResponse('Healthy Cafe'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final result = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );

      expect(requestedHosts, ['primary.example', 'backup.example']);
      expect(result.places.single.name, 'Healthy Cafe');
    });

    test('HTTP 200 Overpass remark error on all endpoints throws serverError',
        () async {
      final requestedHosts = <String>[];
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        client: MockClient((request) async {
          requestedHosts.add(request.url.host);
          return http.Response(
            jsonEncode({
              'version': 0.6,
              'remark': 'runtime error: open64: 0 Success /osm3s_v0.7.62',
            }),
            200,
          );
        }),
      );
      addTearDown(repo.dispose);

      await expectLater(
        repo.fetchNearby(latitude: 17.6300, longitude: 78.4810),
        throwsA(
          isA<NearbyPlacesException>().having(
            (e) => e.type,
            'type',
            NearbyPlacesFailureType.serverError,
          ),
        ),
      );
      expect(requestedHosts, ['primary.example', 'backup.example']);
    });

    test('parses node, way, and relation elements with center coordinates', () {
      final body = jsonEncode({
        'elements': [
          {
            'type': 'node',
            'id': 1,
            'lat': 17.6302,
            'lon': 78.4810,
            'tags': {'name': 'Node Cafe', 'amenity': 'cafe'},
          },
          {
            'type': 'way',
            'id': 2,
            'center': {'lat': 17.6306, 'lon': 78.4812},
            'tags': {'name': 'Way Mall', 'shop': 'mall'},
          },
          {
            'type': 'relation',
            'id': 3,
            'center': {'lat': 17.6310, 'lon': 78.4815},
            'tags': {'name': 'Relation Park', 'leisure': 'park'},
          },
        ],
      });

      final parsed = OverpassNearbyPlacesRepository.parseOverpassResponse(
        body,
        userLatitude: 17.6300,
        userLongitude: 78.4810,
        maxRadiusMeters: 1000,
      );

      expect(parsed.map((p) => p.name).toList(), [
        'Node Cafe',
        'Way Mall',
        'Relation Park',
      ]);
      expect(parsed.map((p) => p.osmType).toList(), [
        'node',
        'way',
        'relation',
      ]);
    });

    test('reuses cache within 150 m and 5 minutes', () async {
      var calls = 0;
      var now = DateTime(2026, 12, 20, 0, 20);
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary, backup],
        clock: () => now,
        client: MockClient((request) async {
          calls++;
          return http.Response(_sampleResponse('Cached Cafe'), 200);
        }),
      );
      addTearDown(repo.dispose);

      final first = await repo.fetchNearby(
        latitude: 17.6300,
        longitude: 78.4810,
      );
      expect(calls, 1);
      expect(first.fromCache, isFalse);

      now = now.add(const Duration(minutes: 2));
      final second = await repo.fetchNearby(
        latitude: 17.6301,
        longitude: 78.4810,
      );
      expect(calls, 1);
      expect(second.fromCache, isTrue);
    });

    test('coalesces concurrent nearby requests with slight GPS jitter',
        () async {
      final gate = Completer<http.Response>();
      var calls = 0;
      final repo = OverpassNearbyPlacesRepository(
        endpoints: [primary],
        client: MockClient((request) {
          calls++;
          return gate.future;
        }),
      );
      addTearDown(repo.dispose);

      final f1 = repo.fetchNearby(latitude: 17.63000, longitude: 78.48100);
      final f2 = repo.fetchNearby(latitude: 17.63010, longitude: 78.48105);

      gate.complete(http.Response(_sampleResponse('Shared Cafe'), 200));
      final results = await Future.wait([f1, f2]);

      expect(calls, 1);
      expect(results[0].places.single.name, 'Shared Cafe');
      expect(results[1].places.single.name, 'Shared Cafe');
    });
  });
}
