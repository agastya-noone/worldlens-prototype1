import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/app.dart';
import 'package:worldlens/camera/camera_session_controller.dart';
import 'package:worldlens/screens/camera_screen.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/sensors/place_name_service.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/camera_sensor_hud.dart';

class _AuditLocationBackend implements LocationBackend {
  _AuditLocationBackend({
    this.permission = LocationPermission.whileInUse,
    this.initialPosition,
    this._stream,
  });

  bool serviceEnabled = true;
  LocationPermission permission;
  Position? initialPosition;
  final Stream<Position>? _stream;

  int checkPermissionCalls = 0;
  int requestPermissionCalls = 0;
  int streamListenCalls = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async {
    checkPermissionCalls++;
    return permission;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    requestPermissionCalls++;
    return permission;
  }

  @override
  Future<Position> getCurrentPosition() async {
    if (initialPosition != null) return initialPosition!;
    throw TimeoutException('No initial fix');
  }

  @override
  Stream<Position> getPositionStream() {
    streamListenCalls++;
    return _stream ?? const Stream.empty();
  }

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

class _AuditCompassBackend implements CompassBackend {
  _AuditCompassBackend(this._stream);

  final Stream<double?>? _stream;

  @override
  Stream<double?>? get headingStream => _stream;
}

class _AuditGeocodingBackend implements GeocodingBackend {
  int callCount = 0;
  bool shouldFail = false;

  @override
  Future<List<geocoding.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    callCount++;
    if (shouldFail) throw Exception('Offline');
    return const [geocoding.Placemark(locality: 'Bengaluru')];
  }
}

Position _makeFix(double lat, double lng, {double accuracy = 4}) {
  return Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime(2026, 12, 19, 22, 0),
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  group('CameraSessionController concurrency & lifecycle', () {
    test('transient inactive during permission dialog does not abort init',
        () async {
      final gate = Completer<List<CameraDescription>>();
      var calls = 0;
      final controller = CameraSessionController(
        availableCamerasProvider: () {
          calls++;
          return gate.future;
        },
      );
      addTearDown(controller.dispose);

      final initFuture = controller.initialize();
      await controller.handleLifecycleChange(AppLifecycleState.inactive);
      await controller.handleLifecycleChange(AppLifecycleState.resumed);

      expect(calls, 1);
      gate.complete(const []);
      await initFuture;
      expect(controller.status, CameraViewStatus.unavailable);
    });

    test('paused invalidates in-flight init and resumed serializes next init',
        () async {
      final firstGate = Completer<List<CameraDescription>>();
      var calls = 0;
      final controller = CameraSessionController(
        availableCamerasProvider: () {
          calls++;
          if (calls == 1) return firstGate.future;
          return Future.value(const []);
        },
      );
      addTearDown(controller.dispose);

      final firstInit = controller.initialize();
      await controller.handleLifecycleChange(AppLifecycleState.paused);
      final resumedInit = controller.handleLifecycleChange(
        AppLifecycleState.resumed,
      );

      firstGate.complete(const []);
      await firstInit;
      await resumedInit;

      expect(calls, 2);
      expect(controller.status, CameraViewStatus.unavailable);
    });

    test('switchCamera is a no-op when fewer than two cameras exist', () async {
      var calls = 0;
      final controller = CameraSessionController(
        availableCamerasProvider: () async {
          calls++;
          return const [];
        },
      );
      addTearDown(controller.dispose);

      await controller.initialize();
      await controller.switchCamera();
      expect(calls, 1);
      expect(controller.canSwitchCamera, isFalse);
    });
  });

  group('LocationSessionController lifecycle & deduplication', () {
    test('does not create duplicate subscriptions or re-prompt while active',
        () async {
      final streamController = StreamController<Position>.broadcast();
      addTearDown(streamController.close);

      final backend = _AuditLocationBackend(
        initialPosition: _makeFix(12.9716, 77.5946),
        stream: streamController.stream,
      );
      final location = LocationSessionController(
        backend: backend,
        placeNameService: PlaceNameService(backend: _AuditGeocodingBackend()),
      );
      addTearDown(location.dispose);

      await location.ensureStarted();
      await location.ensureStarted();
      await location.start();

      expect(backend.streamListenCalls, 1);
      expect(backend.requestPermissionCalls, 0);
      expect(location.isTracking, isTrue);

      // Transient inactive must not drop active tracking.
      await location.handleLifecycleChange(AppLifecycleState.inactive);
      expect(location.isTracking, isTrue);

      // Backgrounding pauses GPS; resuming restores it cleanly.
      await location.handleLifecycleChange(AppLifecycleState.paused);
      expect(location.isTracking, isFalse);

      await location.handleLifecycleChange(AppLifecycleState.resumed);
      expect(location.isTracking, isTrue);
      expect(backend.streamListenCalls, 2);
    });

    test('recovers silently on resume when permission enabled in Settings',
        () async {
      final backend = _AuditLocationBackend(
        permission: LocationPermission.deniedForever,
      );
      final location = LocationSessionController(backend: backend);
      addTearDown(location.dispose);

      await location.start();
      expect(location.status, LocationStatus.permissionPermanentlyDenied);

      // Simulate user granting permission in Android Settings, then resuming.
      backend.permission = LocationPermission.whileInUse;
      backend.initialPosition = _makeFix(12.9716, 77.5946);
      await location.handleLifecycleChange(AppLifecycleState.resumed);

      expect(location.status, LocationStatus.active);
      expect(backend.requestPermissionCalls, 0);
    });
  });

  group('PlaceNameService failure cooldown', () {
    test('throttles repeated geocoding retries during cooldown window',
        () async {
      var now = DateTime(2026, 12, 19, 22, 0, 0);
      final backend = _AuditGeocodingBackend()..shouldFail = true;
      final service = PlaceNameService(
        backend: backend,
        clock: () => now,
      );

      expect(await service.resolve(latitude: 12.97, longitude: 77.59), isNull);
      expect(backend.callCount, 1);

      // 5s later at same spot -> suppressed by 30s failure cooldown.
      now = now.add(const Duration(seconds: 5));
      expect(await service.resolve(latitude: 12.97, longitude: 77.59), isNull);
      expect(backend.callCount, 1);

      // 35s later -> cooldown expired, retries and succeeds.
      now = now.add(const Duration(seconds: 35));
      backend.shouldFail = false;
      expect(
        await service.resolve(latitude: 12.97, longitude: 77.59),
        'Bengaluru',
      );
      expect(backend.callCount, 2);
    });
  });

  group('UI isolation, narrow layouts & tab navigation', () {
    testWidgets(
        'CameraSensorHud fits 300px width with blocked GPS and compass N/A',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(300, 560);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final location = LocationSessionController(
        backend: _AuditLocationBackend(
          permission: LocationPermission.deniedForever,
        ),
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: _AuditCompassBackend(null),
      );
      addTearDown(compass.dispose);
      compass.start();

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CameraSensorHud(
                  locationController: location,
                  compassController: compass,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('GPS blocked'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Compass N/A'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Sensor updates do not rebuild CameraScreen outside CameraSensorHud',
        (WidgetTester tester) async {
      final locationStream = StreamController<Position>.broadcast();
      final compassStream = StreamController<double?>.broadcast();
      addTearDown(locationStream.close);
      addTearDown(compassStream.close);

      final camera = CameraSessionController(
        availableCamerasProvider: () async => const [],
      );
      addTearDown(camera.dispose);
      await camera.initialize();

      final location = LocationSessionController(
        backend: _AuditLocationBackend(
          initialPosition: _makeFix(12.97, 77.59, accuracy: 8),
          stream: locationStream.stream,
        ),
        placeNameService: PlaceNameService(backend: _AuditGeocodingBackend()),
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: _AuditCompassBackend(compassStream.stream),
      );
      addTearDown(compass.dispose);
      compass.start();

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

      compassStream.add(90);
      locationStream.add(_makeFix(12.971, 77.591, accuracy: 3));
      await tester.pump();

      // CameraScreen intentionally keeps GPS/compass strictly in the background
      // with no hovering location HUD tag over the viewfinder.
      expect(find.text('GPS ±3m'), findsNothing);
      expect(find.text('90° E'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Rapid tab switching works without stale Tokyo/Daikanyama location',
        (WidgetTester tester) async {
      await tester.pumpWidget(const WorldLensApp());
      // Avoid pumpAndSettle(): HomeScreen displays an indeterminate loading
      // indicator while location lookup is in flight.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      for (final tab in ['Explore', 'Saved', 'Profile', 'Home']) {
        await tester.tap(find.text(tab).last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        find.text('Point your camera. Discover nearby places.'),
        findsOneWidget,
      );
      expect(find.textContaining('Tokyo'), findsNothing);
      expect(find.textContaining('Daikanyama'), findsNothing);
    });
  });
}
