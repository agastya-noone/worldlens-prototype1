import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/models/nearby_place.dart';
import 'package:worldlens/places/directional_engine.dart';
import 'package:worldlens/places/geo_math.dart';
import 'package:worldlens/places/nearby_places_controller.dart';
import 'package:worldlens/places/nearby_places_repository.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/camera_directional_overlay.dart';
import 'package:worldlens/widgets/nearby_place_sheet.dart';

class _TestLocationBackend implements LocationBackend {
  _TestLocationBackend({
    required this.initialPosition,
    Stream<Position>? stream,
  }) : _stream = stream;

  final Position initialPosition;
  final Stream<Position>? _stream;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition() async => initialPosition;

  @override
  Stream<Position> getPositionStream() => _stream ?? const Stream.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _TestCompassBackend implements CompassBackend {
  _TestCompassBackend(this._stream);

  final Stream<double?>? _stream;

  @override
  Stream<double?>? get headingStream => _stream;
}

class _StaticPlacesRepo implements NearbyPlacesRepository {
  _StaticPlacesRepo(this.places);

  final List<NearbyPlace> places;

  @override
  Future<NearbyPlacesResult> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    bool forceRefresh = false,
  }) async {
    return NearbyPlacesResult(
      places: places,
      fetchedAt: DateTime(2026, 12, 19, 22, 15),
      radiusMeters: radiusMeters,
    );
  }

  @override
  void clearCache() {}
}

Position _gpsPosition({
  double lat = 0.0,
  double lng = 0.0,
  double accuracy = 5.0,
}) {
  return Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime(2026, 12, 19, 22, 15),
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

NearbyPlace _place({
  required String id,
  required String name,
  required double lat,
  required double lng,
  NearbyPlaceCategory category = NearbyPlaceCategory.cafe,
  String? address,
}) {
  return NearbyPlace(
    id: id,
    osmType: 'node',
    osmId: id.hashCode,
    name: name,
    category: category,
    rawCategoryLabel: category.label,
    latitude: lat,
    longitude: lng,
    distanceMeters: 0,
    bearingDegrees: 0,
    address: address,
  );
}

void main() {
  final now = DateTime(2026, 12, 19, 22, 15);
  final userFix = LocationSnapshot(
    latitude: 0.0,
    longitude: 0.0,
    accuracyMeters: 6.0,
    timestamp: now,
    receivedAt: now,
  );

  group('DirectionalEngine math & wraparound', () {
    test('calculates Haversine distance and geographic bearings accurately', () {
      final northDist = GeoMath.distanceMeters(0.0, 0.0, 0.01, 0.0);
      expect(northDist, closeTo(1111.95, 5));
      expect(GeoMath.bearingDegrees(0.0, 0.0, 0.01, 0.0), closeTo(0, 0.1));
      expect(GeoMath.bearingDegrees(0.0, 0.0, 0.0, 0.01), closeTo(90, 0.1));
      expect(GeoMath.bearingDegrees(0.0, 0.0, -0.01, 0.0), closeTo(180, 0.1));
      expect(GeoMath.bearingDegrees(0.0, 0.0, 0.0, -0.01), closeTo(270, 0.1));
    });

    test('normalizes relative bearings across 0/360 degree wraparound', () {
      // Looking 350° NNW, target at 10° NNE -> +20° to the right
      expect(DirectionalEngine.relativeBearing(10, 350), closeTo(20, 0.001));
      // Looking 10° NNE, target at 350° NNW -> -20° to the left
      expect(DirectionalEngine.relativeBearing(350, 10), closeTo(-20, 0.001));
      // Exactly behind
      expect(DirectionalEngine.relativeBearing(180, 0).abs(), closeTo(180, 0.001));
      expect(DirectionalEngine.relativeBearing(0, 180).abs(), closeTo(180, 0.001));
    });

    test('places left, center, and right markers and filters outside FOV', () {
      // At equator (0,0), heading North (0°), FOV = 64° (±32°):
      // Ahead: (0.003, 0.0) -> bearing 0°
      // Left (-18°): sin/cos offset north-northwest
      // Right (+20°): north-northeast
      // Behind / out of FOV (East 90°): (0.0, 0.003)
      final places = [
        _place(id: 'left', name: 'Left Cafe', lat: 0.003, lng: -0.001), // ~ -18.4°
        _place(id: 'ahead', name: 'Ahead Bistro', lat: 0.004, lng: 0.0), // 0°
        _place(id: 'right', name: 'Right Books', lat: 0.003, lng: 0.0011), // ~ +20.1°
        _place(id: 'east', name: 'Out of FOV', lat: 0.0, lng: 0.002), // +90°
      ];

      const engine = DirectionalEngine(
        config: DirectionalConfig(horizontalFovDegrees: 64.0),
      );
      final frame = engine.compute(
        location: userFix,
        headingDegrees: 0.0,
        headingUpdatedAt: now,
        places: places,
        now: now,
      );

      expect(frame.status, DirectionalReadoutStatus.ready);
      expect(frame.markers.length, 3);
      expect(
        frame.markers.any((m) => m.place.id == 'east'),
        isFalse,
      );

      final left = frame.markers.firstWhere((m) => m.place.id == 'left');
      final ahead = frame.markers.firstWhere((m) => m.place.id == 'ahead');
      final right = frame.markers.firstWhere((m) => m.place.id == 'right');

      expect(left.cue, DirectionalCue.left);
      expect(left.normalizedHorizontalX, lessThan(0.5));
      expect(ahead.cue, DirectionalCue.ahead);
      expect(ahead.normalizedHorizontalX, closeTo(0.5, 0.01));
      expect(right.cue, DirectionalCue.right);
      expect(right.normalizedHorizontalX, greaterThan(0.5));
    });

    test('prioritizes nearest venues and assigns non-overlapping lanes', () {
      final places = [
        _place(id: 'far', name: 'Far Cafe', lat: 0.008, lng: 0.0),
        _place(id: 'mid', name: 'Mid Cafe', lat: 0.004, lng: 0.0),
        _place(id: 'near', name: 'Near Cafe', lat: 0.001, lng: 0.0),
        _place(id: 'fourth', name: 'Fourth Cafe', lat: 0.009, lng: 0.0),
      ];

      const engine = DirectionalEngine();
      final frame = engine.compute(
        location: userFix,
        headingDegrees: 0.0,
        headingUpdatedAt: now,
        places: places,
        now: now,
      );

      expect(frame.status, DirectionalReadoutStatus.ready);
      // Max 3 lanes at exact same horizontal X -> nearest 3 kept, sorted by distance
      expect(frame.markers.length, 3);
      expect(frame.markers[0].place.id, 'near');
      expect(frame.markers[0].laneIndex, 0);
      expect(frame.markers[1].place.id, 'mid');
      expect(frame.markers[1].laneIndex, 1);
      expect(frame.markers[2].place.id, 'far');
      expect(frame.markers[2].laneIndex, 2);
    });
  });

  group('DirectionalEngine accuracy & missing sensor guards', () {
    test('hides markers when GPS accuracy is poor or stale', () {
      final places = [
        _place(id: 'near', name: 'Near Cafe', lat: 0.001, lng: 0.0),
      ];
      const engine = DirectionalEngine(
        config: DirectionalConfig(maxAccuracyMeters: 50.0),
      );

      final poorGps = LocationSnapshot(
        latitude: 0.0,
        longitude: 0.0,
        accuracyMeters: 120.0,
        timestamp: now,
        receivedAt: now,
      );
      final poorFrame = engine.compute(
        location: poorGps,
        headingDegrees: 0.0,
        headingUpdatedAt: now,
        places: places,
        now: now,
      );
      expect(poorFrame.status, DirectionalReadoutStatus.poorGpsAccuracy);
      expect(poorFrame.markers, isEmpty);

      final staleGps = LocationSnapshot(
        latitude: 0.0,
        longitude: 0.0,
        accuracyMeters: 5.0,
        timestamp: now.subtract(const Duration(minutes: 2)),
        receivedAt: now.subtract(const Duration(minutes: 2)),
      );
      final staleFrame = engine.compute(
        location: staleGps,
        headingDegrees: 0.0,
        headingUpdatedAt: now,
        places: places,
        now: now,
      );
      expect(staleFrame.status, DirectionalReadoutStatus.staleLocation);
      expect(staleFrame.markers, isEmpty);
    });

    test('handles missing or stale compass heading without fabricating', () {
      final places = [
        _place(id: 'near', name: 'Near Cafe', lat: 0.001, lng: 0.0),
      ];
      const engine = DirectionalEngine();

      final missingCompass = engine.compute(
        location: userFix,
        headingDegrees: null,
        places: places,
        now: now,
      );
      expect(missingCompass.status, DirectionalReadoutStatus.compassUnavailable);
      expect(missingCompass.markers, isEmpty);

      final staleCompass = engine.compute(
        location: userFix,
        headingDegrees: 0.0,
        headingUpdatedAt: now.subtract(const Duration(seconds: 30)),
        places: places,
        now: now,
      );
      expect(staleCompass.status, DirectionalReadoutStatus.compassUnavailable);
      expect(staleCompass.markers, isEmpty);
    });
  });

  group('Compass circular smoothing', () {
    test('smooths smoothly across 359° -> 1° without jumping backwards', () async {
      final stream = StreamController<double?>.broadcast();
      addTearDown(stream.close);

      final compass = CompassSessionController(
        backend: _TestCompassBackend(stream.stream),
        smoothingAlpha: 0.5,
      );
      addTearDown(compass.dispose);
      compass.start();

      stream.add(358.0);
      await Future<void>.delayed(Duration.zero);
      expect(compass.smoothedHeadingDegrees, closeTo(358.0, 0.01));

      // Stepping +4° across North (358° -> 2°) with alpha 0.5 lands at 0°
      stream.add(2.0);
      await Future<void>.delayed(Duration.zero);
      expect(compass.headingDegrees, 0);
    });
  });

  group('CameraDirectionalOverlay widget behavior', () {
    testWidgets(
        'renders left/center/right markers, rotates on heading updates, and opens details on tap',
        (WidgetTester tester) async {
      final nowClock = DateTime(2026, 12, 19, 22, 15);
      final compassStream = StreamController<double?>.broadcast();
      addTearDown(compassStream.close);

      final location = LocationSessionController(
        backend: _TestLocationBackend(
          initialPosition: _gpsPosition(lat: 0.0, lng: 0.0, accuracy: 5.0),
        ),
        clock: () => nowClock,
      );
      addTearDown(location.dispose);

      final compass = CompassSessionController(
        backend: _TestCompassBackend(compassStream.stream),
        smoothingAlpha: 1.0,
        clock: () => nowClock,
      );
      addTearDown(compass.dispose);

      final placesCtrl = NearbyPlacesController(
        locationController: location,
        repository: _StaticPlacesRepo([
          _place(
            id: 'left',
            name: 'Left Espresso',
            lat: 0.003,
            lng: -0.001,
            address: 'West Lane 4',
          ),
          _place(
            id: 'ahead',
            name: 'Center Cinema',
            lat: 0.004,
            lng: 0.0,
            category: NearbyPlaceCategory.cinema,
            address: 'Main Plaza',
          ),
          _place(
            id: 'east',
            name: 'East Park',
            lat: 0.0,
            lng: 0.003,
            category: NearbyPlaceCategory.park,
          ),
        ]),
      );
      addTearDown(placesCtrl.dispose);

      await location.start();
      await placesCtrl.ensureLoaded();
      compass.start();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => SizedBox(
                width: 400,
                height: 520,
                child: CameraDirectionalOverlay(
                  locationController: location,
                  compassController: compass,
                  nearbyPlacesController: placesCtrl,
                  clock: () => nowClock,
                  onSelectPlace: (place) =>
                      showNearbyPlaceDetailSheet(ctx, place),
                ),
              ),
            ),
          ),
        ),
      );

      // Facing North (0°): Left Espresso & Center Cinema visible; East Park outside FOV
      compassStream.add(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('Left Espresso'), findsOneWidget);
      expect(find.text('Center Cinema'), findsOneWidget);
      expect(find.text('East Park'), findsNothing);

      final leftRect = tester.getRect(find.text('Left Espresso'));
      final centerRect = tester.getRect(find.text('Center Cinema'));
      expect(leftRect.left, lessThan(centerRect.left));

      // Rotate phone East (90°): East Park appears, Left & Center disappear
      compassStream.add(90);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('East Park'), findsOneWidget);
      expect(find.text('Left Espresso'), findsNothing);
      expect(find.text('Center Cinema'), findsNothing);

      // Rotate back North and tap Center Cinema -> opens real venue sheet & returns
      compassStream.add(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.text('Center Cinema'));
      await tester.pumpAndSettle();
      expect(find.text('Main Plaza'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Main Plaza'), findsNothing);
      expect(find.text('Center Cinema'), findsOneWidget);
    });

    testWidgets('shows honest banners for poor GPS accuracy and missing compass',
        (WidgetTester tester) async {
      final nowClock = DateTime(2026, 12, 19, 22, 15);
      final location = LocationSessionController(
        backend: _TestLocationBackend(
          initialPosition: _gpsPosition(lat: 0.0, lng: 0.0, accuracy: 95.0),
        ),
        clock: () => nowClock,
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: _TestCompassBackend(null),
        clock: () => nowClock,
      );
      addTearDown(compass.dispose);
      compass.start();

      final placesCtrl = NearbyPlacesController(
        locationController: location,
        repository: _StaticPlacesRepo([
          _place(id: '1', name: 'Hidden Cafe', lat: 0.001, lng: 0.0),
        ]),
      );
      addTearDown(placesCtrl.dispose);
      await placesCtrl.ensureLoaded();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: CameraDirectionalOverlay(
              locationController: location,
              compassController: compass,
              nearbyPlacesController: placesCtrl,
              clock: () => nowClock,
              onSelectPlace: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Waiting for better GPS (±95m)'), findsOneWidget);
      expect(find.text('Hidden Cafe'), findsNothing);
    });

    testWidgets('shows Compass unavailable banner when compass stream is missing',
        (WidgetTester tester) async {
      final nowClock = DateTime(2026, 12, 19, 22, 15);
      final location = LocationSessionController(
        backend: _TestLocationBackend(
          initialPosition: _gpsPosition(lat: 0.0, lng: 0.0, accuracy: 5.0),
        ),
        clock: () => nowClock,
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: _TestCompassBackend(null),
        clock: () => nowClock,
      );
      addTearDown(compass.dispose);
      compass.start();

      final placesCtrl = NearbyPlacesController(
        locationController: location,
        repository: _StaticPlacesRepo([
          _place(id: '1', name: 'Hidden Cafe', lat: 0.001, lng: 0.0),
        ]),
      );
      addTearDown(placesCtrl.dispose);
      await placesCtrl.ensureLoaded();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: CameraDirectionalOverlay(
              locationController: location,
              compassController: compass,
              nearbyPlacesController: placesCtrl,
              clock: () => nowClock,
              onSelectPlace: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Compass unavailable'), findsOneWidget);
      expect(find.text('Hidden Cafe'), findsNothing);
    });
  });
}
