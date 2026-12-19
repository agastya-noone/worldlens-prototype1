import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';
import 'package:worldlens/widgets/camera_sensor_hud.dart';

class _FakeLocationBackend implements LocationBackend {
  _FakeLocationBackend({
    this.serviceEnabled = true,
    this.initialPermission = LocationPermission.whileInUse,
    this.requestedPermission = LocationPermission.whileInUse,
    this.initialPosition,
    this._stream,
  });

  bool serviceEnabled;
  LocationPermission initialPermission;
  LocationPermission requestedPermission;
  Position? initialPosition;
  final Stream<Position>? _stream;
  bool openedLocationSettings = false;
  bool openedAppSettings = false;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => initialPermission;

  @override
  Future<LocationPermission> requestPermission() async => requestedPermission;

  @override
  Future<Position> getCurrentPosition() async {
    if (initialPosition != null) return initialPosition!;
    throw TimeoutException('No initial fix');
  }

  @override
  Stream<Position> getPositionStream() => _stream ?? const Stream.empty();

  @override
  Future<bool> openLocationSettings() async {
    openedLocationSettings = true;
    return true;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings = true;
    return true;
  }
}

class _FakeCompassBackend implements CompassBackend {
  _FakeCompassBackend(this._stream);

  final Stream<double?>? _stream;

  @override
  Stream<double?>? get headingStream => _stream;
}

Position _makePosition({
  double latitude = 35.6495,
  double longitude = 139.7031,
  double accuracy = 4.2,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime(2026, 12, 19, 21, 0),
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
  group('LocationSessionController', () {
    test('acquires initial fix and updates from stream', () async {
      final streamController = StreamController<Position>();
      addTearDown(streamController.close);

      final backend = _FakeLocationBackend(
        initialPosition: _makePosition(accuracy: 5.4),
        stream: streamController.stream,
      );
      final controller = LocationSessionController(backend: backend);
      addTearDown(controller.dispose);

      await controller.start();
      expect(controller.status, LocationStatus.active);
      expect(controller.position?.accuracyMeters, 5.4);
      expect(controller.isTracking, isTrue);

      streamController.add(_makePosition(latitude: 35.6501, accuracy: 3.1));
      await Future<void>.delayed(Duration.zero);

      expect(controller.position?.latitude, 35.6501);
      expect(controller.position?.accuracyMeters, 3.1);

      await controller.stop();
      expect(controller.isTracking, isFalse);
    });

    test('maps denied, permanently denied, and service disabled states',
        () async {
      final denied = LocationSessionController(
        backend: _FakeLocationBackend(
          initialPermission: LocationPermission.denied,
          requestedPermission: LocationPermission.denied,
        ),
      );
      addTearDown(denied.dispose);
      await denied.start();
      expect(denied.status, LocationStatus.permissionDenied);

      final deniedForever = LocationSessionController(
        backend: _FakeLocationBackend(
          initialPermission: LocationPermission.denied,
          requestedPermission: LocationPermission.deniedForever,
        ),
      );
      addTearDown(deniedForever.dispose);
      await deniedForever.start();
      expect(deniedForever.status, LocationStatus.permissionPermanentlyDenied);

      final disabled = LocationSessionController(
        backend: _FakeLocationBackend(serviceEnabled: false),
      );
      addTearDown(disabled.dispose);
      await disabled.start();
      expect(disabled.status, LocationStatus.serviceDisabled);
    });
  });

  group('CompassSessionController', () {
    test('normalizes heading degrees and cardinal directions accurately', () {
      expect(CompassSessionController.normalizeHeading(-10), 350);
      expect(CompassSessionController.normalizeHeading(360), 0);
      expect(CompassSessionController.cardinalFromHeading(0), 'N');
      expect(CompassSessionController.cardinalFromHeading(45), 'NE');
      expect(CompassSessionController.cardinalFromHeading(90), 'E');
      expect(CompassSessionController.cardinalFromHeading(135), 'SE');
      expect(CompassSessionController.cardinalFromHeading(180), 'S');
      expect(CompassSessionController.cardinalFromHeading(225), 'SW');
      expect(CompassSessionController.cardinalFromHeading(270), 'W');
      expect(CompassSessionController.cardinalFromHeading(315), 'NW');
      expect(CompassSessionController.cardinalFromHeading(359), 'N');
    });

    test('handles null/unavailable compass stream without fabricating values',
        () {
      final controller = CompassSessionController(
        backend: _FakeCompassBackend(null),
      );
      addTearDown(controller.dispose);

      controller.start();
      expect(controller.status, CompassStatus.unavailable);
      expect(controller.headingDegrees, isNull);
      expect(controller.cardinalDirection, isNull);
    });

    test('updates heading and cancels subscription on stop', () async {
      final streamController = StreamController<double?>();
      addTearDown(streamController.close);

      final controller = CompassSessionController(
        backend: _FakeCompassBackend(streamController.stream),
      );
      addTearDown(controller.dispose);

      controller.start();
      expect(controller.status, CompassStatus.listening);

      streamController.add(248.4);
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, CompassStatus.active);
      expect(controller.headingDegrees, 248);
      expect(controller.cardinalDirection, 'W');

      await controller.stop();
      expect(controller.isListening, isFalse);
    });
  });

  testWidgets('CameraSensorHud displays real GPS accuracy and compass heading',
      (WidgetTester tester) async {
    final location = LocationSessionController(
      backend: _FakeLocationBackend(
        initialPosition: _makePosition(accuracy: 4.0),
      ),
    );
    addTearDown(location.dispose);
    await location.start();

    final streamController = StreamController<double?>();
    addTearDown(streamController.close);
    final compass = CompassSessionController(
      backend: _FakeCompassBackend(streamController.stream),
    );
    addTearDown(compass.dispose);
    compass.start();

    await tester.pumpWidget(
      MaterialApp(
        theme: WorldLensTheme.dark,
        home: Scaffold(
          body: Center(
            child: CameraSensorHud(
              locationController: location,
              compassController: compass,
            ),
          ),
        ),
      ),
    );

    streamController.add(225);
    await tester.pump();

    expect(find.text('GPS ±4m'), findsOneWidget);
    expect(find.text('225° SW'), findsOneWidget);
  });

  testWidgets('CameraSensorHud shows Retry and Compass N/A when unavailable',
      (WidgetTester tester) async {
    final location = LocationSessionController(
      backend: _FakeLocationBackend(
        initialPermission: LocationPermission.denied,
        requestedPermission: LocationPermission.denied,
      ),
    );
    addTearDown(location.dispose);
    await location.start();

    final compass = CompassSessionController(
      backend: _FakeCompassBackend(null),
    );
    addTearDown(compass.dispose);
    compass.start();

    await tester.pumpWidget(
      MaterialApp(
        theme: WorldLensTheme.dark,
        home: Scaffold(
          body: Center(
            child: CameraSensorHud(
              locationController: location,
              compassController: compass,
            ),
          ),
        ),
      ),
    );

    expect(find.text('GPS denied'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Compass N/A'), findsOneWidget);
  });
}
