import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:worldlens/camera/camera_session_controller.dart';
import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_events.dart';
import 'package:worldlens/data/verified_venues.dart';
import 'package:worldlens/places/current_venue_resolver.dart';
import 'package:worldlens/places/venue_intelligence_repository.dart';
import 'package:worldlens/repositories/offer_repository.dart';
import 'package:worldlens/screens/camera_screen.dart';
import 'package:worldlens/sensors/compass_session_controller.dart';
import 'package:worldlens/sensors/location_session_controller.dart';
import 'package:worldlens/theme/worldlens_theme.dart';

class _QueueFakeOcrBackend implements TextRecognitionBackend {
  _QueueFakeOcrBackend(this._responses);

  final List<Completer<String?> Function()> _responses;
  int calls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> recognizeTextFromFile(String filePath) {
    final index = calls;
    calls++;
    if (index < _responses.length) {
      return _responses[index]().future;
    }
    return Future<String?>.value(null);
  }

  @override
  void dispose() {}
}

class _SimpleFakeOcrBackend implements TextRecognitionBackend {
  _SimpleFakeOcrBackend(this._result, {this.completer});

  String? _result;
  Completer<String?>? completer;
  int calls = 0;

  set result(String? value) => _result = value;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> recognizeTextFromFile(String filePath) async {
    calls++;
    if (completer != null) {
      return completer!.future;
    }
    return _result;
  }

  @override
  void dispose() {}
}

class _UnavailableCompassBackend implements CompassBackend {
  const _UnavailableCompassBackend();

  @override
  Stream<double?>? get headingStream => null;
}

class _FixedLocationBackend implements LocationBackend {
  _FixedLocationBackend(this._position);

  final Position _position;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition() async => _position;

  @override
  Stream<Position> getPositionStream() => const Stream<Position>.empty();

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

LocationSnapshot _fix({
  required double lat,
  required double lng,
  double accuracy = 8.0,
}) {
  return LocationSnapshot(
    latitude: lat,
    longitude: lng,
    accuracyMeters: accuracy,
    timestamp: DateTime(2026, 12, 20, 4, 0),
  );
}

Position _cmrtcPosition() => Position(
      latitude: 17.59713,
      longitude: 78.48622,
      timestamp: DateTime(2026, 12, 20, 4, 0),
      accuracy: 8.0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

void main() {
  const catalog = VerifiedVenueCatalog();
  const matcher = VenueSignageMatcher(venueCatalog: catalog);
  final cmrtcFix = _fix(lat: 17.59713, lng: 78.48622, accuracy: 8.0);

  group('Phase 2A visual matcher (GPS-independent)', () {
    test('1. matches CBIT full name', () {
      final result = matcher.match(
        text: 'Chaitanya Bharathi Institute of Technology, Gandipet',
        location: null,
      );

      expect(result, isNotNull);
      expect(result!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(
        result.venue.officialName,
        'Chaitanya Bharathi Institute of Technology',
      );
      expect(result.confidence, greaterThanOrEqualTo(0.95));
    });

    test('2. matches CBIT acronym and OCR confusion CB1T', () {
      final exact = matcher.match(text: 'CBIT', location: null);
      expect(exact, isNotNull);
      expect(exact!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(exact.matchedAlias, 'CBIT');

      final ocrTypo = matcher.match(text: 'CB1T HYDERABAD', location: null);
      expect(ocrTypo, isNotNull);
      expect(ocrTypo!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
    });

    test('3. matches CBIT while GPS is physically at CMR Technical Campus', () {
      final result = matcher.match(
        text: 'Chaitanya Bharathi Institute of Technology\nCBIT',
        location: cmrtcFix,
      );

      expect(result, isNotNull);
      expect(result!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(
        result.venue.officialName,
        'Chaitanya Bharathi Institute of Technology',
      );
      // Distance is populated purely as supporting context (~29 km).
      expect(result.distanceMeters, isNotNull);
      expect(result.distanceMeters!, greaterThan(20000));
    });

    test('4. matches CBIT with GPS unavailable and leaves distance null', () {
      final result = matcher.match(text: 'CBIT Hyderabad', location: null);

      expect(result, isNotNull);
      expect(result!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(result.distanceMeters, isNull);
      expect(result.bearingDegrees, isNull);
    });

    test('5. matches CMR Technical Campus aliases', () {
      for (final text in [
        'CMR Technical Campus',
        'CMRTC',
        'CMR College Technical Campus',
        'CMR Technical Campus Auditorium',
      ]) {
        final result = matcher.match(text: text, location: null);
        expect(result, isNotNull, reason: 'Expected match for: $text');
        expect(result!.venue.id, VerifiedVenueCatalog.cmrtcCanonicalId);
      }
    });

    test('6. maps YUGMORA \'26 and YUGMORA 26 aliases to CMR Technical Campus',
        () {
      for (final text in ["YUGMORA '26", 'YUGMORA 26']) {
        final result = matcher.match(text: text, location: null);
        expect(result, isNotNull, reason: 'Expected match for: $text');
        expect(result!.venue.id, VerifiedVenueCatalog.cmrtcCanonicalId);
      }
      // Pure digits/generic words must not falsely trigger YUGMORA 26.
      expect(matcher.match(text: 'HACKATHON 26', location: null), isNull);
    });

    test('7. matches JNTUH aliases', () {
      for (final text in [
        'JNTUH',
        'JNTU Hyderabad',
        'Jawaharlal Nehru Technological University Hyderabad',
        'JNTU',
      ]) {
        final result = matcher.match(text: text, location: null);
        expect(result, isNotNull, reason: 'Expected match for: $text');
        expect(result!.venue.id, VerifiedVenueCatalog.jntuhCanonicalId);
      }
    });

    test('8. matches VNR VJIET aliases', () {
      for (final text in [
        'VNR',
        'VNRVJIET',
        'VNR VJIET',
        'Vignana Jyothi Institute of Engineering and Technology',
      ]) {
        final result = matcher.match(text: text, location: null);
        expect(result, isNotNull, reason: 'Expected match for: $text');
        expect(result!.venue.id, VerifiedVenueCatalog.vnrVjietCanonicalId);
      }
    });

    test('9. rejects generic signage terms alone', () {
      for (final text in [
        'MAIN GATE',
        'PARKING',
        'EXIT ONLY',
        'INSTITUTE OF ENGINEERING AND TECHNOLOGY',
        'COLLEGE ROAD HYDERABAD',
      ]) {
        expect(
          matcher.match(text: text, location: cmrtcFix),
          isNull,
          reason: 'Should not match generic text: $text',
        );
      }
    });

    test('10. rejects ambiguous text naming two competing campuses equally',
        () {
      expect(
        matcher.match(text: 'CBIT vs JNTUH Hackathon', location: null),
        isNull,
      );
      // Full campus name still beats a secondary "Affiliated to JNTUH" line.
      final affiliated = matcher.match(
        text: 'CMR Technical Campus\nAffiliated to JNTUH',
        location: null,
      );
      expect(affiliated, isNotNull);
      expect(affiliated!.venue.id, VerifiedVenueCatalog.cmrtcCanonicalId);
    });

    test('11. GPS distance never changes visual match confidence', () {
      final withoutGps = matcher.match(text: 'CBIT', location: null);
      final withNearGps = matcher.match(
        text: 'CBIT',
        location: _fix(lat: 17.390614, lng: 78.3181, accuracy: 5.0),
      );
      final withPoorFarGps = matcher.match(
        text: 'CBIT',
        location: _fix(lat: 28.6139, lng: 77.2090, accuracy: 500.0),
      );

      expect(withoutGps, isNotNull);
      expect(withNearGps, isNotNull);
      expect(withPoorFarGps, isNotNull);
      expect(withNearGps!.confidence, withoutGps!.confidence);
      expect(withPoorFarGps!.confidence, withoutGps.confidence);
      expect(withNearGps.venue.id, withPoorFarGps.venue.id);
    });
  });

  group('Phase 2A scanner concurrency & manual rescan', () {
    test('12. blocks duplicate concurrent scans while a scan is active',
        () async {
      final gate = Completer<String?>();
      final backend = _QueueFakeOcrBackend([() => gate]);
      final scanner = ThrottledSignageScanner(
        backend: backend,
        matcher: matcher,
      );
      addTearDown(scanner.dispose);

      final firstFuture = scanner.scanFile(
        filePath: 'scan1.jpg',
        bypassThrottle: true,
      );
      final duplicateFuture = scanner.scanFile(
        filePath: 'scan2.jpg',
        bypassThrottle: true,
      );

      expect(scanner.isScanning, isTrue);
      gate.complete('CBIT');

      final first = await firstFuture;
      final duplicate = await duplicateFuture;

      expect(backend.calls, 1);
      expect(first, isNotNull);
      expect(first!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(duplicate, isNull);
      expect(scanner.isScanning, isFalse);
    });

    test('13. immediate manual Rescan works when bypassThrottle is true',
        () async {
      final now = DateTime(2026, 12, 20, 4, 0, 0);
      final backend = _SimpleFakeOcrBackend('CBIT');
      final scanner = ThrottledSignageScanner(
        backend: backend,
        matcher: matcher,
        minInterval: const Duration(milliseconds: 2500),
        clock: () => now,
      );
      addTearDown(scanner.dispose);

      final first = await scanner.scanFile(
        filePath: 'a.jpg',
        bypassThrottle: true,
      );
      expect(first!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);

      // Without elapsed time, manual rescan immediately scans again.
      backend.result = 'JNTUH';
      final second = await scanner.scanFile(
        filePath: 'b.jpg',
        bypassThrottle: true,
      );
      expect(backend.calls, 2);
      expect(second!.venue.id, VerifiedVenueCatalog.jntuhCanonicalId);
    });
  });

  group('Phase 2A CameraScreen UI states', () {
    testWidgets(
        '14 & 15. geofence fallback, scanning, CBIT override at CMRTC, failure, Rescan, and Clear',
        (WidgetTester tester) async {
      final session = CameraSessionController(
        availableCamerasProvider: () async => const [],
      );
      addTearDown(session.dispose);

      final location = LocationSessionController(
        backend: _FixedLocationBackend(_cmrtcPosition()),
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: const _UnavailableCompassBackend(),
      );
      addTearDown(compass.dispose);

      final scanGate = Completer<String?>();
      final ocrBackend = _SimpleFakeOcrBackend('CBIT', completer: scanGate);
      final scanner = ThrottledSignageScanner(
        backend: ocrBackend,
        matcher: matcher,
      );
      addTearDown(scanner.dispose);

      final intelligenceRepo = CompositeVenueIntelligenceRepository(
        eventRepository: VerifiedCuratedEventRepository(venueCatalog: catalog),
        offerRepository: const UnconnectedOfferRepository(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: CameraScreen(
            sessionController: session,
            locationController: location,
            compassController: compass,
            signageScanner: scanner,
            intelligenceRepository: intelligenceRepo,
            venueCatalog: catalog,
            currentVenueResolver: const CurrentVenueResolver(
              venueCatalog: catalog,
            ),
            eventRepository:
                VerifiedCuratedEventRepository(venueCatalog: catalog),
            captureImagePath: () async => 'fake_sign.jpg',
            previewOverride: const ColoredBox(color: Colors.black),
            initialAutoScanEnabled: false,
            onClose: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // State A & 15: Geofence fallback shows CMR Technical Campus honestly.
      expect(find.text('Auto-Scan'), findsOneWidget);
      expect(find.text('CMR Technical Campus'), findsOneWidget);
      expect(find.textContaining('Geofence'), findsOneWidget);
      expect(find.text('Scan Building'), findsOneWidget);

      // State B: Scanning state disables duplicate tap and shows progress label.
      await tester.tap(find.text('Scan Building'));
      await tester.pump();

      expect(find.text('Reading building sign...'), findsWidgets);

      // Complete OCR with CBIT while GPS is physically at CMRTC.
      scanGate.complete('Chaitanya Bharathi Institute of Technology');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      // State C: Entire active card shows CBIT (NOT CMRTC!).
      expect(find.text('RECOGNIZED VIA CAMERA'), findsOneWidget);
      expect(
        find.text('Chaitanya Bharathi Institute of Technology'),
        findsOneWidget,
      );
      expect(find.textContaining('Geofence'), findsNothing);
      expect(find.textContaining("YUGMORA '26"), findsNothing);
      expect(find.text('Clear'), findsOneWidget);
      expect(find.text('Rescan'), findsOneWidget);

      // State D: Intentional Rescan releases the existing lock and runs one
      // manual scan; when nothing matches, it returns to nearby/geofence state
      // with honest failure feedback.
      ocrBackend.completer = null;
      ocrBackend.result = 'PARKING ONLY';
      await tester.tap(find.text('Rescan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      expect(find.text('No matching venue found'), findsOneWidget);
      expect(find.text('RECOGNIZED VIA CAMERA'), findsNothing);
      expect(find.text('CMR Technical Campus'), findsOneWidget);
      expect(find.textContaining('Geofence'), findsOneWidget);

      // Re-scan CBIT and verify Clear removes visual match and returns cleanly
      // to geofence mode.
      ocrBackend.result = 'Chaitanya Bharathi Institute of Technology';
      await tester.tap(find.text('Scan Building'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(find.text('RECOGNIZED VIA CAMERA'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      expect(find.text('RECOGNIZED VIA CAMERA'), findsNothing);
      expect(find.text('CMR Technical Campus'), findsOneWidget);
      expect(find.textContaining('Geofence'), findsOneWidget);
    });

    testWidgets(
        'renders recognized card without overflow at 320px width and reduced motion',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final session = CameraSessionController(
        availableCamerasProvider: () async => const [],
      );
      addTearDown(session.dispose);

      final location = LocationSessionController(
        backend: _FixedLocationBackend(_cmrtcPosition()),
      );
      addTearDown(location.dispose);
      await location.start();

      final compass = CompassSessionController(
        backend: const _UnavailableCompassBackend(),
      );
      addTearDown(compass.dispose);

      final ocrBackend = _SimpleFakeOcrBackend(
        'Chaitanya Bharathi Institute of Technology',
      );
      final scanner = ThrottledSignageScanner(
        backend: ocrBackend,
        matcher: matcher,
      );
      addTearDown(scanner.dispose);

      final intelligenceRepo = CompositeVenueIntelligenceRepository(
        eventRepository: VerifiedCuratedEventRepository(venueCatalog: catalog),
        offerRepository: const UnconnectedOfferRepository(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: WorldLensTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              disableAnimations: true,
            ),
            child: CameraScreen(
              sessionController: session,
              locationController: location,
              compassController: compass,
              signageScanner: scanner,
              intelligenceRepository: intelligenceRepo,
              venueCatalog: catalog,
              currentVenueResolver: const CurrentVenueResolver(
                venueCatalog: catalog,
              ),
              eventRepository:
                  VerifiedCuratedEventRepository(venueCatalog: catalog),
              captureImagePath: () async => 'narrow_sign.jpg',
              previewOverride: const ColoredBox(color: Colors.black),
              initialAutoScanEnabled: false,
              onClose: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Scan Building'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('RECOGNIZED VIA CAMERA'), findsOneWidget);
      expect(
        find.text('Chaitanya Bharathi Institute of Technology'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
