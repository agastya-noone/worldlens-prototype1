import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/camera/camera_session_controller.dart';
import 'package:worldlens/screens/camera_screen.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/sensors/place_name_service.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/location_header_label.dart';

class _FakeGeocodingBackend implements GeocodingBackend {
  _FakeGeocodingBackend({this.placemarks = const [], this.shouldThrow = false});

  List<geocoding.Placemark> placemarks;
  bool shouldThrow;
  int callCount = 0;

  @override
  Future<List<geocoding.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    callCount++;
    if (shouldThrow) throw Exception('Geocoder unavailable');
    return placemarks;
  }
}

class _MockLocationBackend implements LocationBackend {
  _MockLocationBackend({
    this.serviceEnabled = true,
    this.permission = LocationPermission.whileInUse,
    this.position,
  });

  bool serviceEnabled;
  LocationPermission permission;
  Position? position;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => permission;

  @override
  Future<Position> getCurrentPosition() async {
    if (position != null) return position!;
    throw TimeoutException('No fix');
  }

  @override
  Stream<Position> getPositionStream() => const Stream.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _NullCompassBackend implements CompassBackend {
  const _NullCompassBackend();

  @override
  Stream<double?>? get headingStream => null;
}

Position _pos(double lat, double lng) {
  return Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime(2026, 12, 19, 21, 30),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  group('PlaceNameService', () {
    test('formats locality and city and caches within 250 m', () async {
      final backend = _FakeGeocodingBackend(
        placemarks: const [
          geocoding.Placemark(
            subLocality: 'Indiranagar',
            locality: 'Bengaluru',
          ),
        ],
      );
      final service = PlaceNameService(backend: backend);

      final first = await service.resolve(latitude: 12.9716, longitude: 77.5946);
      expect(first, 'Indiranagar, Bengaluru');
      expect(backend.callCount, 1);

      // Tiny GPS drift (< 250 m) reuses cached label without re-geocoding.
      final second = await service.resolve(latitude: 12.9718, longitude: 77.5948);
      expect(second, 'Indiranagar, Bengaluru');
      expect(backend.callCount, 1);

      // Meaningful movement (>= 250 m) triggers fresh geocoding lookup.
      final third = await service.resolve(latitude: 12.9800, longitude: 77.5946);
      expect(third, 'Indiranagar, Bengaluru');
      expect(backend.callCount, 2);
    });

    test('returns null cleanly when geocoding fails', () async {
      final backend = _FakeGeocodingBackend(shouldThrow: true);
      final service = PlaceNameService(backend: backend);

      final result = await service.resolve(latitude: 12.9716, longitude: 77.5946);
      expect(result, isNull);
    });
  });

  group('LocationHeaderLabel', () {
    testWidgets('shows loading state while idle', (WidgetTester tester) async {
      final location = LocationSessionController(
        backend: _MockLocationBackend(),
      );
      addTearDown(location.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: LocationHeaderLabel(
              locationController: location,
              onTapActive: () {},
            ),
          ),
        ),
      );

      expect(find.text('Locating…'), findsOneWidget);
      expect(find.textContaining('Tokyo'), findsNothing);
    });

    testWidgets('shows real resolved locality and city on success',
        (WidgetTester tester) async {
      final geocoder = _FakeGeocodingBackend(
        placemarks: const [
          geocoding.Placemark(
            subLocality: 'Koramangala',
            locality: 'Bengaluru',
          ),
        ],
      );
      final location = LocationSessionController(
        backend: _MockLocationBackend(position: _pos(12.9352, 77.6245)),
        placeNameService: PlaceNameService(backend: geocoder),
      );
      addTearDown(location.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: LocationHeaderLabel(
              locationController: location,
              onTapActive: () {},
            ),
          ),
        ),
      );

      await location.start();
      await tester.pump();

      expect(find.text('Koramangala, Bengaluru'), findsOneWidget);
      expect(find.textContaining('Tokyo'), findsNothing);
    });

    testWidgets('shows denied and unavailable states without mocking Tokyo',
        (WidgetTester tester) async {
      final denied = LocationSessionController(
        backend: _MockLocationBackend(permission: LocationPermission.denied),
      );
      addTearDown(denied.dispose);
      await denied.start();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: LocationHeaderLabel(
              locationController: denied,
              onTapActive: () {},
            ),
          ),
        ),
      );

      expect(find.text('Location permission needed'), findsOneWidget);
      expect(find.textContaining('Tokyo'), findsNothing);

      final unavailable = LocationSessionController(
        backend: _MockLocationBackend(serviceEnabled: false),
      );
      addTearDown(unavailable.dispose);
      await unavailable.start();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: LocationHeaderLabel(
              locationController: unavailable,
              onTapActive: () {},
            ),
          ),
        ),
      );

      expect(find.text('Location turned off'), findsOneWidget);
      expect(find.textContaining('Tokyo'), findsNothing);
    });
  });

  group('CameraScreen friendly errors', () {
    test('never exposes raw Java exception text to the user', () async {
      final controller = CameraSessionController(
        availableCamerasProvider: () async => throw CameraException(
          'IllegalArgumentException',
          'java.lang.IllegalArgumentException: No supported surface combination '
              'is found for camera device - Id: 0. PREVIEW 1280x720, '
              'STILL_CAPTURE JPEG 1280x720',
        ),
      );
      addTearDown(controller.dispose);

      await controller.initialize();

      expect(controller.status, CameraViewStatus.error);
      expect(controller.errorMessage, isNotNull);
      expect(
        controller.errorMessage!,
        isNot(contains('IllegalArgumentException')),
      );
      expect(controller.errorMessage!, isNot(contains('java.lang')));
    });

    testWidgets('error card fits small Android screens and retries cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var attempts = 0;
      final camera = CameraSessionController(
        availableCamerasProvider: () async {
          attempts++;
          throw CameraException(
            'cameraDisconnected',
            'Camera disconnected.',
          );
        },
      );
      addTearDown(camera.dispose);
      final location = LocationSessionController(
        backend: _MockLocationBackend(serviceEnabled: false),
      );
      addTearDown(location.dispose);
      final compass = CompassSessionController(
        backend: const _NullCompassBackend(),
      );
      addTearDown(compass.dispose);

      await camera.initialize();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: CameraScreen(
            sessionController: camera,
            locationController: location,
            compassController: compass,
            onClose: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Camera Error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(attempts, 2);
    });
  });
}
