import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/places/geo_math.dart';
import 'package:worldlens/places/nearby_places_controller.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/places/overpass_nearby_places_repository.dart';
import 'package:worldlens/screens/explore_screen.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/sensors/place_name_service.dart';
import 'package:worldlens/theme/worldlens_theme.dart';

class _StubLocationBackend implements LocationBackend {
  _StubLocationBackend({this.initialPosition, this._stream});

  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  Position? initialPosition;
  final Stream<Position>? _stream;
  int streamListenCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => permission;

  @override
  Future<Position> getCurrentPosition() async {
    if (initialPosition != null) return initialPosition!;
    throw TimeoutException('No fix');
  }

  @override
  Stream<Position> getPositionStream() {
    streamListenCount++;
    return _stream ?? const Stream.empty();
  }

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _StubGeocoder implements GeocodingBackend {
  @override
  Future<List<geocoding.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async => const [];
}

class _FakeNearbyRepo implements NearbyPlacesRepository {
  _FakeNearbyRepo({this.error, this.completer});

  List<NearbyPlace> places = const [];
  NearbyPlacesException? error;
  Completer<NearbyPlacesResult>? completer;
  int fetchCount = 0;
  int? lastRadius;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    bool forceRefresh = false,
  }) async {
    fetchCount++;
    lastRadius = radiusMeters;
    if (completer != null && !completer!.isCompleted) {
      return completer!.future;
    }
    if (error != null) throw error!;
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 19, 22, 15),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() {}
}

Position _fix(double lat, double lng) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime(2026, 12, 19, 22, 15),
  accuracy: 4,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  group('GeoMath', () {
    test(
      'calculates distance, bearing, and cardinal directions accurately',
      () {
        expect(GeoMath.distanceMeters(12.97, 77.59, 12.97, 77.59), 0);

        // Moving ~0.01 deg north at equator/low lat is ~1112 m, bearing ~0° N
        final northDist = GeoMath.distanceMeters(12.97, 77.59, 12.98, 77.59);
        expect(northDist, inInclusiveRange(1100, 1125));
        expect(
          GeoMath.bearingDegrees(12.97, 77.59, 12.98, 77.59),
          closeTo(0, 0.5),
        );
        expect(GeoMath.cardinalFromBearing(0), 'N');

        // Moving east: bearing ~90° E
        expect(
          GeoMath.bearingDegrees(12.97, 77.59, 12.97, 77.60),
          closeTo(90, 0.5),
        );
        expect(GeoMath.cardinalFromBearing(90), 'E');

        // Moving south: bearing ~180° S
        expect(
          GeoMath.bearingDegrees(12.97, 77.59, 12.96, 77.59),
          closeTo(180, 0.5),
        );
        expect(GeoMath.formatDistance(142.4), '142 m');
        expect(GeoMath.formatDistance(1250), '1.3 km');
        expect(GeoMath.formatRadius(1000), '1 km');
      },
    );
  });

  group('OverpassNearbyPlacesRepository parsing & classification', () {
    test(
      'parses node, way, and relation; skips invalid; deduplicates; sorts',
      () {
        const originLat = 12.9716;
        const originLng = 77.5946;

        final payload = jsonEncode({
          'elements': [
            // Way further away (north ~330m)
            {
              'type': 'way',
              'id': 201,
              'center': {'lat': 12.9746, 'lon': 77.5946},
              'tags': {'name': 'Cubbon Park', 'leisure': 'park'},
            },
            // Node cafe closest (~111m east)
            {
              'type': 'node',
              'id': 101,
              'lat': 12.9716,
              'lon': 77.5956,
              'tags': {
                'name': 'Third Wave Coffee',
                'amenity': 'cafe',
                'addr:street': 'Church Street',
                'opening_hours': '08:00-23:00',
              },
            },
            // Co-located duplicate way for Third Wave Coffee (no address/hours)
            {
              'type': 'way',
              'id': 102,
              'center': {'lat': 12.97165, 'lon': 77.59562},
              'tags': {'name': 'third wave   coffee', 'amenity': 'cafe'},
            },
            // Duplicate element id (should be ignored)
            {
              'type': 'node',
              'id': 101,
              'lat': 12.9716,
              'lon': 77.5956,
              'tags': {'name': 'Third Wave Coffee', 'amenity': 'cafe'},
            },
            // Relation attraction (~222m south)
            {
              'type': 'relation',
              'id': 301,
              'center': {'lat': 12.9696, 'lon': 77.5946},
              'tags': {'name': 'City Art Museum', 'tourism': 'museum'},
            },
            // Missing name -> skipped (never fabricated)
            {
              'type': 'node',
              'id': 401,
              'lat': 12.9717,
              'lon': 77.5947,
              'tags': {'amenity': 'cafe'},
            },
            // Missing coordinates -> skipped (never fabricated)
            {
              'type': 'way',
              'id': 402,
              'tags': {'name': 'Ghost Mall', 'shop': 'mall'},
            },
          ],
        });

        final places = OverpassNearbyPlacesRepository.parseOverpassResponse(
          payload,
          userLatitude: originLat,
          userLongitude: originLng,
          maxRadiusMeters: 1000,
        );

        expect(places.length, 3);
        // Sorted nearest -> farthest
        expect(places[0].name, 'Third Wave Coffee');
        expect(places[0].osmType, 'node'); // Kept richer node over empty way
        expect(places[0].category, NearbyPlaceCategory.cafe);
        expect(places[0].address, 'Church Street');
        expect(places[0].openingHours, '08:00-23:00');
        expect(places[0].bearingDegrees, closeTo(90, 1));

        expect(places[1].name, 'City Art Museum');
        expect(places[1].osmType, 'relation');
        expect(places[1].category, NearbyPlaceCategory.attraction);
        expect(places[1].address, isNull); // Missing stays null

        expect(places[2].name, 'Cubbon Park');
        expect(places[2].category, NearbyPlaceCategory.park);
      },
    );

    test('classifies all supported OSM categories accurately', () {
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'amenity': 'cafe'}).$1,
        NearbyPlaceCategory.cafe,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'amenity': 'restaurant'})
            .$1,
        NearbyPlaceCategory.restaurant,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'shop': 'books'}).$1,
        NearbyPlaceCategory.shopping,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'shop': 'convenience'}).$1,
        NearbyPlaceCategory.convenience,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'shop': 'mall'}).$1,
        NearbyPlaceCategory.mall,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'amenity': 'cinema'}).$1,
        NearbyPlaceCategory.cinema,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'amenity': 'theatre'}).$1,
        NearbyPlaceCategory.entertainment,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'leisure': 'park'}).$1,
        NearbyPlaceCategory.park,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({'tourism': 'attraction'})
            .$1,
        NearbyPlaceCategory.attraction,
      );
      expect(
        OverpassNearbyPlacesRepository.classifyTags({
          'amenity': 'community_centre',
        }).$1,
        NearbyPlaceCategory.other,
      );
    });
  });

  group('OverpassNearbyPlacesRepository network, cache & error handling', () {
    test(
      'caches within 150 m and 5 minutes, sends User-Agent, refreshes on move',
      () async {
        var now = DateTime(2026, 12, 19, 22, 0);
        var httpCalls = 0;
        String? sentUserAgent;

        final client = MockClient((request) async {
          httpCalls++;
          sentUserAgent = request.headers['User-Agent'];
          return http.Response(
            jsonEncode({
              'elements': [
                {
                  'type': 'node',
                  'id': 1,
                  'lat': 12.9720,
                  'lon': 77.5946,
                  'tags': {'name': 'Blossom Cafe', 'amenity': 'cafe'},
                },
              ],
            }),
            200,
          );
        });

        final repo = OverpassNearbyPlacesRepository(
          client: client,
          clock: () => now,
        );
        addTearDown(repo.dispose);

        final first = await repo.fetchNearby(
          latitude: 12.9716,
          longitude: 77.5946,
        );
        expect(httpCalls, 1);
        expect(first.fromCache, isFalse);
        expect(sentUserAgent, contains('WorldLens'));

        // 20 m drift, 1 min later -> served from cache without network hit
        now = now.add(const Duration(minutes: 1));
        final second = await repo.fetchNearby(
          latitude: 12.9717,
          longitude: 77.5946,
        );
        expect(httpCalls, 1);
        expect(second.fromCache, isTrue);

        // 500 m move -> triggers fresh Overpass call
        final third = await repo.fetchNearby(
          latitude: 12.9760,
          longitude: 77.5946,
        );
        expect(httpCalls, 2);
        expect(third.fromCache, isFalse);
      },
    );

    test(
      'handles offline, timeout, rate limit, empty, and malformed JSON',
      () async {
        final offlineRepo = OverpassNearbyPlacesRepository(
          client: MockClient(
            (_) async => throw const SocketException('Offline'),
          ),
        );
        addTearDown(offlineRepo.dispose);
        await expectLater(
          offlineRepo.fetchNearby(latitude: 12.97, longitude: 77.59),
          throwsA(
            isA<NearbyPlacesException>().having(
              (e) => e.type,
              'type',
              NearbyPlacesFailureType.networkUnavailable,
            ),
          ),
        );

        final timeoutRepo = OverpassNearbyPlacesRepository(
          client: MockClient((_) async => throw TimeoutException('Slow')),
        );
        addTearDown(timeoutRepo.dispose);
        await expectLater(
          timeoutRepo.fetchNearby(latitude: 12.97, longitude: 77.59),
          throwsA(
            isA<NearbyPlacesException>().having(
              (e) => e.type,
              'type',
              NearbyPlacesFailureType.timeout,
            ),
          ),
        );

        final rateRepo = OverpassNearbyPlacesRepository(
          client: MockClient((_) async => http.Response('Too Many', 429)),
        );
        addTearDown(rateRepo.dispose);
        await expectLater(
          rateRepo.fetchNearby(latitude: 12.97, longitude: 77.59),
          throwsA(
            isA<NearbyPlacesException>().having(
              (e) => e.type,
              'type',
              NearbyPlacesFailureType.rateLimited,
            ),
          ),
        );

        final malformedRepo = OverpassNearbyPlacesRepository(
          client: MockClient(
            (_) async => http.Response('<html>error</html>', 200),
          ),
        );
        addTearDown(malformedRepo.dispose);
        await expectLater(
          malformedRepo.fetchNearby(latitude: 12.97, longitude: 77.59),
          throwsA(
            isA<NearbyPlacesException>().having(
              (e) => e.type,
              'type',
              NearbyPlacesFailureType.malformedResponse,
            ),
          ),
        );

        final emptyRepo = OverpassNearbyPlacesRepository(
          client: MockClient(
            (_) async => http.Response(jsonEncode({'elements': []}), 200),
          ),
        );
        addTearDown(emptyRepo.dispose);
        final emptyResult = await emptyRepo.fetchNearby(
          latitude: 12.97,
          longitude: 77.59,
        );
        expect(emptyResult.places, isEmpty);
      },
    );
  });

  group('NearbyPlacesController coordination', () {
    test(
      'shares location stream and refreshes only after >= 200 m movement',
      () async {
        final stream = StreamController<Position>.broadcast();
        addTearDown(stream.close);

        final backend = _StubLocationBackend(
          initialPosition: _fix(12.9716, 77.5946),
          stream: stream.stream,
        );
        final location = LocationSessionController(
          backend: backend,
          placeNameService: PlaceNameService(backend: _StubGeocoder()),
        );
        addTearDown(location.dispose);

        final repo = _FakeNearbyRepo();
        final controller = NearbyPlacesController(
          locationController: location,
          repository: repo,
        );
        addTearDown(controller.dispose);

        await controller.ensureLoaded();
        expect(backend.streamListenCount, 1);
        expect(repo.fetchCount, 1);

        // Tiny 20 m GPS update -> does not re-query API
        stream.add(_fix(12.9717, 77.5946));
        await Future<void>.delayed(Duration.zero);
        expect(repo.fetchCount, 1);

        // 350 m displacement -> queries again without creating new GPS stream
        stream.add(_fix(12.9750, 77.5946));
        await Future<void>.delayed(Duration.zero);
        expect(backend.streamListenCount, 1);
        expect(repo.fetchCount, 2);

        // Radius change -> queries with new radius
        await controller.setRadius(2000);
        expect(repo.lastRadius, 2000);
        expect(repo.fetchCount, 3);
      },
    );
  });

  group('ExploreScreen UI states & interactions', () {
    testWidgets(
      'shows loading, places, filter chips, details sheet & OSM attribution',
      (WidgetTester tester) async {
        final location = LocationSessionController(
          backend: _StubLocationBackend(
            initialPosition: _fix(12.9716, 77.5946),
          ),
          placeNameService: PlaceNameService(backend: _StubGeocoder()),
        );
        addTearDown(location.dispose);

        final completer = Completer<NearbyPlacesResult>();
        final repo = _FakeNearbyRepo(completer: completer);
        final controller = NearbyPlacesController(
          locationController: location,
          repository: repo,
        );
        addTearDown(controller.dispose);

        await location.start();

        await tester.pumpWidget(
          MaterialApp(
            theme: WorldLensTheme.dark,
            home: Scaffold(
              body: ExploreScreen(
                nearbyPlacesController: controller,
                onOpenCamera: () {},
                onGoHome: () {},
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Nearby places'), findsOneWidget);
        expect(find.text('1 km'), findsOneWidget);
        expect(find.textContaining('Searching OpenStreetMap'), findsOneWidget);

        completer.complete(
          NearbyPlacesResult(
            fetchedAt: DateTime(2026, 12, 19, 22, 15),
            radiusMeters: 1000,
            places: const [
              NearbyPlace(
                id: 'osm:node:1',
                osmType: 'node',
                osmId: 1,
                name: 'Matteo Coffea',
                category: NearbyPlaceCategory.cafe,
                rawCategoryLabel: 'Cafe',
                latitude: 12.972,
                longitude: 77.595,
                distanceMeters: 85,
                bearingDegrees: 45,
                address: 'Church Street',
              ),
              NearbyPlace(
                id: 'osm:way:2',
                osmType: 'way',
                osmId: 2,
                name: 'Freedom Park',
                category: NearbyPlaceCategory.park,
                rawCategoryLabel: 'Park',
                latitude: 12.975,
                longitude: 77.594,
                distanceMeters: 380,
                bearingDegrees: 0,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Matteo Coffea'), findsOneWidget);
        expect(find.text('85 m'), findsOneWidget);
        expect(find.text('Freedom Park'), findsOneWidget);
        expect(find.textContaining('OpenStreetMap'), findsWidgets);

        // Tap venue -> opens factual details sheet without fabricated hours
        await tester.tap(find.text('Matteo Coffea'));
        await tester.pumpAndSettle();

        expect(find.text('Church Street'), findsOneWidget);
        expect(
          find.text('Opening hours not available in OpenStreetMap'),
          findsOneWidget,
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Filter by Cafes -> only Matteo Coffea remains
        await tester.tap(find.text('Cafes (1)'));
        await tester.pump();
        expect(find.text('Matteo Coffea'), findsOneWidget);
        expect(find.text('Freedom Park'), findsNothing);
      },
    );

    testWidgets('shows network error with working Retry and empty state', (
      WidgetTester tester,
    ) async {
      final location = LocationSessionController(
        backend: _StubLocationBackend(initialPosition: _fix(12.9716, 77.5946)),
      );
      addTearDown(location.dispose);
      await location.start();

      final repo = _FakeNearbyRepo(
        error: const NearbyPlacesException(
          type: NearbyPlacesFailureType.networkUnavailable,
          message: 'No internet connection.',
        ),
      );
      final controller = NearbyPlacesController(
        locationController: location,
        repository: repo,
        initialRadiusMeters: 1000,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: ExploreScreen(
              nearbyPlacesController: controller,
              onOpenCamera: () {},
              onGoHome: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Could Not Load Places'), findsOneWidget);
      expect(find.text('No internet connection.'), findsOneWidget);

      // Fix repo to return empty list -> tapping Retry transitions to empty state
      repo.error = null;
      repo.places = const [];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No places found nearby'), findsOneWidget);
      expect(find.text('Expand to 2 km'), findsOneWidget);
    });
  });
}
