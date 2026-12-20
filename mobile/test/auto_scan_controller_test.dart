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
  group('AutoScanController presence-aware lock, lifecycle, and manual scans',
      () {
    test('defaults to ON with 2.5s interval and waits until camera is ready',
        () {
      final timers = _FakeTimerQueue();
      final controller = AutoScanController(
        performScan: () async => null,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      expect(controller.autoScanEnabled, isTrue);
      expect(controller.interval, const Duration(milliseconds: 2500));
      expect(timers.activeTimers, isEmpty);

      controller.setCameraReady(true);
      expect(timers.activeTimers.length, 1);
    });

    test('same-venue presence scan retains lock and resets miss counter',
        () async {
      final timers = _FakeTimerQueue();
      SignageRecognitionResult? next = _cbitMatch();
      final controller = AutoScanController(
        performScan: () async => next,
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      // Initial match locks CBIT and keeps low-rate presence verification active.
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(timers.activeTimers.length, 1);

      // 1 miss retains CBIT.
      next = null;
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(controller.consecutiveMisses, 1);

      // Re-detecting CBIT resets misses to 0.
      next = _cbitMatch();
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(controller.consecutiveMisses, 0);
    });

    test('two consecutive misses dismiss the locked card automatically',
        () async {
      final timers = _FakeTimerQueue();
      SignageRecognitionResult? next = _cbitMatch();
      final controller = AutoScanController(
        performScan: () async => next,
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.isVenueLocked, isTrue);

      next = null;
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.isVenueLocked, isTrue); // 1 miss keeps card.

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.isVenueLocked, isFalse); // 2 misses dismisses card.
      expect(timers.activeTimers.length, 1); // Keeps discovering.
    });

    test(
        'different venue requires two consecutive consistent detections to switch',
        () async {
      final timers = _FakeTimerQueue();
      SignageRecognitionResult? next = _cbitMatch();
      final controller = AutoScanController(
        performScan: () async => next,
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);

      // Single inconsistent JNTUH detection does NOT switch.
      next = _jntuhMatch();
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);
      expect(controller.pendingSwitchCount, 1);

      // Second consecutive JNTUH detection switches smoothly.
      timers.fireLatest();
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.lockedMatch?.venue.id,
        VerifiedVenueCatalog.jntuhCanonicalId,
      );
      expect(controller.pendingSwitchCount, 0);
    });

    test('Auto-Scan OFF stops automatic presence verification while keeping card',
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

      controller.setAutoScanEnabled(false);
      expect(timers.activeTimers, isEmpty);
      expect(controller.isVenueLocked, isTrue);
    });

    test('Clear releases lock and resumes Auto-Scan only when enabled', () async {
      final timers = _FakeTimerQueue();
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
      expect(timers.activeTimers.length, 1);

      controller.setAutoScanEnabled(false);
      controller.clearLock();
      expect(timers.activeTimers, isEmpty);
    });

    test('background, screen inactive, and dispose pause/cancel safely',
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

      controller.handleAppLifecycleState(AppLifecycleState.paused);
      expect(timers.activeTimers, isEmpty);
      controller.handleAppLifecycleState(AppLifecycleState.resumed);
      expect(timers.activeTimers.length, 1);

      controller.setScreenActive(false);
      expect(timers.activeTimers, isEmpty);
      controller.setScreenActive(true);
      expect(timers.activeTimers.length, 1);

      final scheduled = timers.activeTimers.single;
      controller.dispose();
      expect(scheduled.canceled, isTrue);
      scheduled.fire();
      await Future<void>.delayed(Duration.zero);
      expect(scans, 0);
    });

    test('no overlapping captures and manual Rescan replaces lock immediately',
        () async {
      final timers = _FakeTimerQueue();
      final gate = Completer<SignageRecognitionResult?>();
      var scans = 0;
      var useGate = true;
      final controller = AutoScanController(
        performScan: () {
          scans++;
          if (useGate) return gate.future;
          return Future<SignageRecognitionResult?>.value(_jntuhMatch());
        },
        initialCameraReady: true,
        timerFactory: timers.create,
      );
      addTearDown(controller.dispose);

      timers.fireLatest();
      final overlap = controller.triggerManualScan();
      expect(scans, 1);
      expect(timers.activeTimers, isEmpty);

      gate.complete(_cbitMatch());
      await overlap;
      expect(controller.lockedMatch?.venue.id, VerifiedVenueCatalog.cbitCanonicalId);

      useGate = false;
      await controller.triggerManualScan();
      expect(scans, 2);
      expect(
        controller.lockedMatch?.venue.id,
        VerifiedVenueCatalog.jntuhCanonicalId,
      );
    });
  });
}
