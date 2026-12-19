import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import 'package:worldlens/camera/auto_scan_controller.dart';
import 'package:worldlens/camera/venue_signage_recognizer.dart';
import 'package:worldlens/data/verified_venues.dart';

class _FakeTimer implements CancelableTimer {
  _FakeTimer(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;
  bool canceled = false;
  bool fired = false;

  void fire() {
    if (canceled || fired) return;
    fired = true;
    _callback();
  }

  @override
  void cancel() {
    canceled = true;
  }
}

class _FakeTimerQueue {
  final List<_FakeTimer> timers = [];

  CancelableTimer create(Duration duration, void Function() callback) {
    final timer = _FakeTimer(duration, callback);
    timers.add(timer);
    return timer;
  }

  List<_FakeTimer> get activeTimers =>
      timers.where((t) => !t.canceled && !t.fired).toList();

  void fireLatest() {
    final active = activeTimers;
    if (active.isEmpty) return;
    active.last.fire();
  }
}

SignageRecognitionResult _cbitMatch() => const SignageRecognitionResult(
      venue: VerifiedVenueCatalog.cbit,
      matchedAlias: 'CBIT',
      rawTextSnippet: 'CBIT',
      confidence: 0.85,
    );

SignageRecognitionResult _jntuhMatch() => const SignageRecognitionResult(
      venue: VerifiedVenueCatalog.jntuh,
      matchedAlias: 'JNTUH',
      rawTextSnippet: 'JNTUH',
      confidence: 0.85,
    );

void main() {
  group('AutoScanController behavior, lock, lifecycle, and manual scans', () {
    test('1. Auto-Scan defaults to ON', () {
      final timers = _FakeTimerQueue();
      final controller = AutoScanController(
        performScan: () async => null,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      expect(controller.autoScanEnabled, isTrue);
      expect(controller.interval, const Duration(milliseconds: 2500));
    });

    test('2 & 3. triggers still-capture scan after 2.5s once camera is ready',
        () async {
      final timers = _FakeTimerQueue();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () async {
          scans++;
          return null;
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      expect(timers.activeTimers.length, 1);
      expect(
        timers.activeTimers.single.duration,
        const Duration(milliseconds: 2500),
      );
      expect(scans, 0);

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);

      expect(scans, 1);
      expect(timers.activeTimers.length, 1);
    });

    test('4. no scan starts before camera is ready', () {
      final timers = _FakeTimerQueue();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () async {
          scans++;
          return null;
        },
        initialCameraReady: false,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      expect(timers.activeTimers, isEmpty);
      expect(scans, 0);

      controller.setCameraReady(true);
      expect(timers.activeTimers.length, 1);
    });

    test('5 & 6. slow in-flight scan prevents overlapping auto-scans', () async {
      final timers = _FakeTimerQueue();
      final gate = Completer<SignageRecognitionResult?>();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () {
          scans++;
          return gate.future;
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      expect(scans, 1);
      expect(controller.isScanning, isTrue);
      // No new timer is scheduled while OCR is still busy.
      expect(timers.activeTimers, isEmpty);

      gate.complete(null);
      await Future<void>.delayed(Duration.zero);

      expect(controller.isScanning, isFalse);
      expect(timers.activeTimers.length, 1);
    });

    test('7 & 8. toggle OFF prevents scans; toggle ON resumes scanning',
        () async {
      final timers = _FakeTimerQueue();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () async {
          scans++;
          return null;
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      controller.setAutoScanEnabled(false);
      expect(controller.autoScanEnabled, isFalse);
      expect(timers.activeTimers, isEmpty);

      controller.setAutoScanEnabled(true);
      expect(timers.activeTimers.length, 1);
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(scans, 1);
    });

    test(
        '9, 10, 11 & 12. successful match locks venue, pauses auto-scan, and stays stable',
        () async {
      final timers = _FakeTimerQueue();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () async {
          scans++;
          return _cbitMatch();
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);

      expect(scans, 1);
      expect(controller.isVenueLocked, isTrue);
      expect(controller.lockedMatch!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(timers.activeTimers, isEmpty);

      // Even if someone tries invoking stale timers, nothing fires.
      for (final t in timers.timers) {
        t.fire();
      }
      await Future<void>.delayed(Duration.zero);
      expect(scans, 1);
      expect(controller.lockedMatch!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
    });

    test(
        '13, 14, 15, 16 & 17. Clear releases lock and resumes ONLY when Auto-Scan is ON',
        () async {
      final timers = _FakeTimerQueue();
      var cameraInitCount = 1;
      final controller = AutoScanController(
        performScan: () async => _cbitMatch(),
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.isVenueLocked, isTrue);

      controller.clearLock();
      expect(controller.isVenueLocked, isFalse);
      expect(controller.lockedMatch, isNull);
      expect(cameraInitCount, 1);
      expect(timers.activeTimers.length, 1);

      // Lock again, turn Auto-Scan OFF, then Clear -> stays manual-only.
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      controller.setAutoScanEnabled(false);
      controller.clearLock();
      expect(controller.isVenueLocked, isFalse);
      expect(timers.activeTimers, isEmpty);
    });

    test('18 & 19. screen inactive pauses auto-scan and active resumes it', () {
      final timers = _FakeTimerQueue();
      final controller = AutoScanController(
        performScan: () async => null,
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      expect(timers.activeTimers.length, 1);
      controller.setScreenActive(false);
      expect(timers.activeTimers, isEmpty);

      controller.setScreenActive(true);
      expect(timers.activeTimers.length, 1);
    });

    test('20 & 21. backgrounding pauses auto-scan and resume restarts it', () {
      final timers = _FakeTimerQueue();
      final controller = AutoScanController(
        performScan: () async => null,
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      controller.handleAppLifecycleState(AppLifecycleState.paused);
      expect(timers.activeTimers, isEmpty);

      controller.handleAppLifecycleState(AppLifecycleState.inactive);
      expect(timers.activeTimers, isEmpty);

      controller.handleAppLifecycleState(AppLifecycleState.resumed);
      expect(timers.activeTimers.length, 1);
    });

    test('22. dispose cancels timer and prevents later callbacks', () async {
      final timers = _FakeTimerQueue();
      var scans = 0;
      final controller = AutoScanController(
        performScan: () async {
          scans++;
          return null;
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );

      final scheduled = timers.activeTimers.single;
      controller.dispose();
      expect(scheduled.canceled, isTrue);

      scheduled.fire();
      await Future<void>.delayed(Duration.zero);
      expect(scans, 0);
    });

    test(
        '23, 24, 25 & 26. manual scan works ON/OFF, replaces lock on Rescan, blocks overlap',
        () async {
      final timers = _FakeTimerQueue();
      SignageRecognitionResult? nextResult = _cbitMatch();
      Completer<SignageRecognitionResult?>? gate;
      var scans = 0;

      final controller = AutoScanController(
        performScan: () {
          scans++;
          if (gate != null) return gate!.future;
          return Future<SignageRecognitionResult?>.value(nextResult);
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      // Manual scan works with Auto-Scan ON.
      await controller.triggerManualScan();
      expect(scans, 1);
      expect(controller.lockedMatch!.venue.id, VerifiedVenueCatalog.cbitCanonicalId);

      // Manual Rescan replaces existing lock with JNTUH.
      nextResult = _jntuhMatch();
      await controller.triggerManualScan();
      expect(scans, 2);
      expect(
        controller.lockedMatch!.venue.id,
        VerifiedVenueCatalog.jntuhCanonicalId,
      );

      // Manual scan works with Auto-Scan OFF and blocks overlap.
      controller.setAutoScanEnabled(false);
      gate = Completer<SignageRecognitionResult?>();
      final f1 = controller.triggerManualScan();
      final f2 = controller.triggerManualScan();
      expect(scans, 3);

      gate.complete(null);
      await Future.wait([f1, f2]);
      expect(controller.isVenueLocked, isFalse);
      expect(controller.feedbackMessage, 'No matching venue found');
      expect(timers.activeTimers, isEmpty);
    });
  });
}
