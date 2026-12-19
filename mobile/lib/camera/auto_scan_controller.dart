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

/// Lifecycle-aware safe Auto-Scan scheduler with anti-flicker venue locking.
///
/// Key guarantees:
/// - **Auto-Scan defaults ON** with a **2.5-second** cooldown measured *after*
///   the previous scan finishes (no queued callbacks or overlapping scans).
/// - **Still capture only** — delegates exclusively to [performScan] (never
///   continuous image streaming).
/// - **Anti-flicker venue lock** — a successful visual venue match immediately
///   pauses Auto-Scan until the user explicitly taps `Clear` or `Rescan`.
/// - **Strict lifecycle safety** — pauses when inactive, backgrounded, camera
///   not ready, screen hidden, or disposed.
class AutoScanController extends ChangeNotifier {
  AutoScanController({
    required PerformSingleScan performScan,
    this.interval = const Duration(milliseconds: 2500),
    bool initialAutoScanEnabled = true,
    bool initialCameraReady = false,
    bool initialScreenActive = true,
    bool initialAppInForeground = true,
    ScanTimerFactory? timerFactory,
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
  final ScanTimerFactory _timerFactory;

  bool _autoScanEnabled;
  bool _isCameraReady;
  bool _isScreenActive;
  bool _isAppInForeground;
  bool _isScanning = false;
  bool _disposed = false;
  int _scanGeneration = 0;

  SignageRecognitionResult? _lockedMatch;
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
  SignageRecognitionResult? get lockedMatch => _lockedMatch;
  String? get feedbackMessage => _feedbackMessage;

  /// True only when every precondition for automatic scanning is satisfied.
  bool get canAutoScanNow =>
      !_disposed &&
      _autoScanEnabled &&
      _isScreenActive &&
      _isAppInForeground &&
      _isCameraReady &&
      !_isScanning &&
      !isVenueLocked;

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
    _feedbackMessage = null;
    _syncScheduling();
    _safeNotify();
  }

  /// Executes one immediate manual still-capture OCR scan.
  ///
  /// If a venue is currently locked (intentional `Rescan`), releases the
  /// previous lock before scanning so a new match replaces it, or returns to
  /// normal nearby/geofence state when nothing matches.
  Future<SignageRecognitionResult?> triggerManualScan() async {
    if (_disposed || !_isCameraReady || _isScanning) return null;

    _cancelTimer();
    if (_lockedMatch != null) {
      _lockedMatch = null;
    }
    _feedbackMessage = null;
    return _runScan(isManual: true);
  }

  Future<SignageRecognitionResult?> _runScan({required bool isManual}) async {
    if (_disposed || _isScanning || !_isCameraReady) return null;
    if (!isManual && !canAutoScanNow) return null;

    _cancelTimer();
    final generation = ++_scanGeneration;
    _isScanning = true;
    _feedbackMessage = null;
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

        if (match != null) {
          _lockedMatch = match;
          _feedbackMessage = null;
        } else if (failedWithError) {
          if (isManual) {
            _feedbackMessage = 'Could not scan building sign. Please retry.';
          }
        } else {
          // Only show no-match feedback banner for deliberate manual scans or
          // quietly leave nearby mode uncluttered on auto-scan misses.
          if (isManual) {
            _feedbackMessage = 'No matching venue found';
          }
        }

        _syncScheduling();
        _safeNotify();
      }
    }

    return match;
  }

  void _syncScheduling() {
    if (!canAutoScanNow) {
      _cancelTimer();
      return;
    }
    if (_timer == null) {
      _timer = _timerFactory(interval, _onTimerFired);
    }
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
