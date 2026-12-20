import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState, ChangeNotifier;

import 'venue_signage_recognizer.dart';

/// Minimal cancelable timer handle so tests can inject deterministic fake clocks.
abstract class CancelableTimer {
  void cancel();
}

class _DartCancelableTimer implements CancelableTimer {
  _DartCancelableTimer(this._timer);

  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}

typedef ScanTimerFactory = CancelableTimer Function(
  Duration duration,
  void Function() callback,
);

CancelableTimer _defaultTimerFactory(
  Duration duration,
  void Function() callback,
) {
  return _DartCancelableTimer(Timer(duration, callback));
}

/// Callback executing a single safe still-capture + on-device OCR recognition
/// pass (`CameraController.takePicture()` → `ThrottledSignageScanner.scanFile`).
typedef PerformSingleScan = Future<SignageRecognitionResult?> Function();

/// Lifecycle-aware safe Auto-Scan scheduler with a **presence-aware
/// anti-flicker venue lock**.
///
/// Key guarantees:
/// - **Auto-Scan defaults ON** with a **2.5-second** completion-based interval
///   (no queued callbacks or overlapping captures).
/// - **Still capture only** — delegates exclusively to [performScan] (never
///   continuous image streaming).
/// - **Presence-aware anti-flicker lock**:
///   - Same venue recognized → resets miss/switch counters and retains the
///     exact existing match without flickering.
///   - 1 missed scan → retains the card (anti-flicker).
///   - 2 consecutive misses → dismisses the card and restores nearby discovery.
///   - 1 detection of a different venue → retains the current locked venue.
///   - 2 consecutive consistent detections of the same different venue →
///     switches smoothly to the new venue.
/// - **Auto-Scan OFF** stops all automatic presence verification; the locked
///   card stays until manual `Clear` or `Rescan`.
/// - **Strict lifecycle safety** — pauses when inactive, backgrounded, camera
///   not ready, screen hidden, or disposed.
class AutoScanController extends ChangeNotifier {
  AutoScanController({
    required PerformSingleScan performScan,
    this.interval = const Duration(milliseconds: 2500),
    this.missesToDismiss = 2,
    this.detectionsToSwitch = 2,
    bool initialAutoScanEnabled = true,
    bool initialCameraReady = false,
    bool initialScreenActive = true,
    bool initialAppInForeground = true,
    ScanTimerFactory? timerFactory,
  // The public named argument is retained for callers.
  // ignore: prefer_initializing_formals
  })  : _performScan = performScan,
        _autoScanEnabled = initialAutoScanEnabled,
        _isCameraReady = initialCameraReady,
        _isScreenActive = initialScreenActive,
        _isAppInForeground = initialAppInForeground,
        _timerFactory = timerFactory ?? _defaultTimerFactory {
    _syncScheduling();
  }

  final PerformSingleScan _performScan;
  final Duration interval;

  /// Consecutive misses required to auto-dismiss the locked venue card.
  final int missesToDismiss;

  /// Consecutive consistent detections required to switch to a different venue.
  final int detectionsToSwitch;
  final ScanTimerFactory _timerFactory;

  bool _autoScanEnabled;
  bool _isCameraReady;
  bool _isScreenActive;
  bool _isAppInForeground;
  bool _isScanning = false;
  bool _disposed = false;
  int _scanGeneration = 0;

  SignageRecognitionResult? _lockedMatch;
  int _consecutiveMisses = 0;
  String? _pendingSwitchVenueId;
  int _pendingSwitchCount = 0;
  String? _feedbackMessage;
  CancelableTimer? _timer;

  bool get autoScanEnabled => _autoScanEnabled;
  bool get isCameraReady => _isCameraReady;
  bool get isScreenActive => _isScreenActive;
  bool get isAppInForeground => _isAppInForeground;
  bool get isScanning => _isScanning;
  bool get isDisposed => _disposed;
  bool get isVenueLocked => _lockedMatch != null;
  bool get hasScheduledTimer => _timer != null;
  int get consecutiveMisses => _consecutiveMisses;
  int get pendingSwitchCount => _pendingSwitchCount;
  SignageRecognitionResult? get lockedMatch => _lockedMatch;
  String? get feedbackMessage => _feedbackMessage;

  /// True whenever automatic discovery OR low-rate presence verification is
  /// permitted to run.
  bool get canAutoScanNow =>
      !_disposed &&
      _autoScanEnabled &&
      _isScreenActive &&
      _isAppInForeground &&
      _isCameraReady &&
      !_isScanning;

  void setAutoScanEnabled(bool enabled) {
    if (_disposed || _autoScanEnabled == enabled) return;
    _autoScanEnabled = enabled;
    _syncScheduling();
    _safeNotify();
  }

  void setCameraReady(bool ready) {
    if (_disposed || _isCameraReady == ready) return;
    _isCameraReady = ready;
    _syncScheduling();
  }

  void setScreenActive(bool active) {
    if (_disposed || _isScreenActive == active) return;
    _isScreenActive = active;
    _syncScheduling();
  }

  void handleAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    final foreground = state == AppLifecycleState.resumed;
    if (_isAppInForeground == foreground) return;
    _isAppInForeground = foreground;
    _syncScheduling();
  }

  /// Dismisses transient feedback messages (e.g. "No matching venue found").
  void dismissFeedback() {
    if (_disposed || _feedbackMessage == null) return;
    _feedbackMessage = null;
    _safeNotify();
  }

  /// Clears the recognized visual venue lock and resumes Auto-Scan only if
  /// Auto-Scan is ON and the camera/app lifecycle allows it.
  ///
  /// Never restarts or reinitializes the camera controller.
  void clearLock() {
    if (_disposed) return;
    _lockedMatch = null;
    _resetPresenceCounters();
    _feedbackMessage = null;
    _syncScheduling();
    _safeNotify();
  }

  /// Executes one immediate manual still-capture OCR scan.
  ///
  /// If a venue is currently locked (intentional `Rescan`), releases the
  /// previous lock before scanning so a new match replaces it immediately, or
  /// returns to normal nearby/geofence state when nothing matches.
  Future<SignageRecognitionResult?> triggerManualScan() async {
    if (_disposed || !_isCameraReady || _isScanning) return null;

    _cancelTimer();
    _lockedMatch = null;
    _resetPresenceCounters();
    _feedbackMessage = null;
    return _runScan(isManual: true);
  }

  Future<SignageRecognitionResult?> _runScan({required bool isManual}) async {
    if (_disposed || _isScanning || !_isCameraReady) return null;
    if (!isManual && !canAutoScanNow) return null;

    _cancelTimer();
    final generation = ++_scanGeneration;
    _isScanning = true;
    if (isManual) {
      _feedbackMessage = null;
    }
    _safeNotify();

    SignageRecognitionResult? match;
    var failedWithError = false;

    try {
      match = await _performScan();
    } catch (_) {
      failedWithError = true;
    } finally {
      if (!_disposed && generation == _scanGeneration) {
        _isScanning = false;

        if (isManual || _lockedMatch == null) {
          if (match != null) {
            _lockedMatch = match;
            _resetPresenceCounters();
            _feedbackMessage = null;
          } else if (failedWithError && isManual) {
            _feedbackMessage = 'Could not scan building sign. Please retry.';
          } else if (isManual) {
            _feedbackMessage = 'No matching venue found';
          }
        } else {
          // Presence-aware anti-flicker update while a venue is locked.
          if (match == null) {
            _pendingSwitchVenueId = null;
            _pendingSwitchCount = 0;
            _consecutiveMisses++;
            if (_consecutiveMisses >= missesToDismiss) {
              _lockedMatch = null;
              _resetPresenceCounters();
            }
          } else if (match.venue.id == _lockedMatch!.venue.id) {
            // Same venue confirmed — reset counters, keep exact existing card.
            _resetPresenceCounters();
          } else {
            // Different venue spotted — require consecutive agreement before switching.
            _consecutiveMisses = 0;
            if (_pendingSwitchVenueId == match.venue.id) {
              _pendingSwitchCount++;
            } else {
              _pendingSwitchVenueId = match.venue.id;
              _pendingSwitchCount = 1;
            }
            if (_pendingSwitchCount >= detectionsToSwitch) {
              _lockedMatch = match;
              _resetPresenceCounters();
              _feedbackMessage = null;
            }
          }
        }

        _syncScheduling();
        _safeNotify();
      }
    }

    return match;
  }

  void _resetPresenceCounters() {
    _consecutiveMisses = 0;
    _pendingSwitchVenueId = null;
    _pendingSwitchCount = 0;
  }

  void _syncScheduling() {
    if (!canAutoScanNow) {
      _cancelTimer();
      return;
    }
    _timer ??= _timerFactory(interval, _onTimerFired);
  }

  void _onTimerFired() {
    _timer = null;
    if (!canAutoScanNow) return;
    _runScan(isManual: false);
  }

  void _cancelTimer() {
    final active = _timer;
    _timer = null;
    active?.cancel();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _scanGeneration++;
    _cancelTimer();
    super.dispose();
  }
}
