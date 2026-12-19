import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

/// Explicit view states for the device compass sensor.
enum CompassStatus {
  idle,
  listening,
  active,
  unavailable,
  error,
}

/// Injectable compass stream boundary so tests never require real sensor hardware.
abstract class CompassBackend {
  Stream<double?>? get headingStream;
}

/// Default Android/iOS implementation backed by `flutter_compass`.
class FlutterCompassBackend implements CompassBackend {
  const FlutterCompassBackend();

  @override
  Stream<double?>? get headingStream {
    final events = FlutterCompass.events;
    if (events == null) return null;
    return events.map((event) => event.heading);
  }
}

/// Manages real-time compass heading updates while the camera screen is active.
///
/// Normalizes headings to `0–359°`, applies shortest-angle circular smoothing to
/// dampen minor sensor jitter without wraparound glitches across `359° ↔ 0°`,
/// and records timestamps so consumers can reject stale readings.
class CompassSessionController extends ChangeNotifier {
  CompassSessionController({
    CompassBackend? backend,
    double smoothingAlpha = 0.35,
    this._minNotificationInterval = const Duration(milliseconds: 45),
    DateTime Function()? clock,
  })  : _backend = backend ?? const FlutterCompassBackend(),
        _smoothingAlpha = smoothingAlpha.clamp(0.05, 1.0),
        _clock = clock ?? DateTime.now;

  final CompassBackend _backend;
  final double _smoothingAlpha;
  final Duration _minNotificationInterval;
  final DateTime Function() _clock;

  CompassStatus _status = CompassStatus.idle;
  double? _smoothedHeading;
  int? _headingDegrees;
  DateTime? _lastUpdatedAt;
  DateTime? _lastNotifiedAt;
  StreamSubscription<double?>? _subscription;
  bool _disposed = false;

  CompassStatus get status => _status;

  /// Smoothed continuous heading in `[0.0, 360.0)`, or `null` if unavailable.
  double? get smoothedHeadingDegrees => _smoothedHeading;

  /// Normalized integer heading in `0..359`, or `null` if unavailable.
  int? get headingDegrees => _headingDegrees;

  /// Timestamp of the last valid compass reading.
  DateTime? get lastUpdatedAt => _lastUpdatedAt;

  /// Cardinal label (`N`, `NE`, `E`, `SE`, `S`, `SW`, `W`, `NW`), or `null`.
  String? get cardinalDirection => _headingDegrees == null
      ? null
      : cardinalFromHeading(_headingDegrees!.toDouble());

  bool get isListening => _subscription != null;

  /// Normalizes any angle in degrees into `0..359`.
  static int normalizeHeading(double rawDegrees) {
    final wrapped = ((rawDegrees % 360.0) + 360.0) % 360.0;
    return wrapped.round() % 360;
  }

  /// Normalizes any continuous angle in degrees into `[0.0, 360.0)`.
  static double normalizeContinuous(double rawDegrees) {
    return ((rawDegrees % 360.0) + 360.0) % 360.0;
  }

  /// Maps a degree heading to one of 8 compass cardinal directions.
  static String cardinalFromHeading(double rawDegrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final normalized = normalizeHeading(rawDegrees);
    final index = ((normalized + 22.5) / 45.0).floor() % directions.length;
    return directions[index];
  }

  /// Starts listening to device compass events.
  void start() {
    if (_disposed || _subscription != null) return;

    Stream<double?>? stream;
    try {
      stream = _backend.headingStream;
    } catch (_) {
      _clearHeading(CompassStatus.unavailable);
      return;
    }

    if (stream == null) {
      _clearHeading(CompassStatus.unavailable);
      return;
    }

    _status = CompassStatus.listening;
    _safeNotify();

    _subscription = stream.listen(
      (rawHeading) {
        if (_disposed) return;

        if (rawHeading == null || rawHeading.isNaN || rawHeading.isInfinite) {
          if (_status != CompassStatus.unavailable || _headingDegrees != null) {
            _clearHeading(CompassStatus.unavailable);
          }
          return;
        }

        final target = normalizeContinuous(rawHeading);
        final nextSmoothed = _smoothedHeading == null
            ? target
            : _smoothCircular(_smoothedHeading!, target, _smoothingAlpha);
        final nextRounded = normalizeHeading(nextSmoothed);

        final now = _clock();
        final rawDelta = _smoothedHeading == null
            ? 180.0
            : _shortestDelta(_smoothedHeading!, target).abs();
        final smoothedDelta = _smoothedHeading == null
            ? 180.0
            : _shortestDelta(_smoothedHeading!, nextSmoothed).abs();

        // Suppress tiny jitter ticks within the notification interval while
        // always passing significant rotations (>= 4° raw turn) immediately.
        final withinThrottleWindow = _lastNotifiedAt != null &&
            now.difference(_lastNotifiedAt!) < _minNotificationInterval &&
            rawDelta < 4.0;
        final unchanged = _status == CompassStatus.active &&
            _headingDegrees == nextRounded &&
            smoothedDelta < 0.4;

        if (withinThrottleWindow || unchanged) {
          _lastUpdatedAt = now;
          return;
        }

        _smoothedHeading = nextSmoothed;
        _headingDegrees = nextRounded;
        _lastUpdatedAt = now;
        _lastNotifiedAt = now;
        _status = CompassStatus.active;
        _safeNotify();
      },
      onError: (Object error) {
        if (_disposed) return;
        _clearHeading(CompassStatus.error);
      },
    );
  }

  static double _shortestDelta(double fromDeg, double toDeg) {
    return ((toDeg - fromDeg + 540.0) % 360.0) - 180.0;
  }

  static double _smoothCircular(double currentDeg, double targetDeg, double alpha) {
    final delta = _shortestDelta(currentDeg, targetDeg);
    return normalizeContinuous(currentDeg + alpha * delta);
  }

  void _clearHeading(CompassStatus nextStatus) {
    _smoothedHeading = null;
    _headingDegrees = null;
    _lastUpdatedAt = null;
    _lastNotifiedAt = null;
    _status = nextStatus;
    _safeNotify();
  }

  /// Stops listening to compass events.
  Future<void> stop() async {
    final existing = _subscription;
    _subscription = null;
    if (existing != null) {
      await existing.cancel();
    }
  }

  /// Responds to app lifecycle events to save battery when backgrounded.
  Future<void> handleLifecycleChange(AppLifecycleState state) async {
    if (_disposed) return;

    switch (state) {
      case AppLifecycleState.inactive:
        return;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        await stop();
      case AppLifecycleState.resumed:
        if (_subscription == null && _status != CompassStatus.unavailable) {
          start();
        }
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final existing = _subscription;
    _subscription = null;
    if (existing != null) {
      existing.cancel();
    }
    super.dispose();
  }
}
