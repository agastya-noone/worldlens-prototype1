import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'place_name_service.dart';

/// Explicit view states for foreground GPS location tracking.
enum LocationStatus {
  idle,
  initializing,
  active,
  permissionDenied,
  permissionPermanentlyDenied,
  serviceDisabled,
  unavailable,
  error,
}

/// Immutable snapshot of a real geographic fix reported by the device GPS.
class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.timestamp,
    DateTime? receivedAt,
  }) : receivedAt = receivedAt ?? timestamp;

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime timestamp;
  final DateTime receivedAt;
}

/// Injectable platform boundary so unit/widget tests never require real GPS hardware.
abstract class LocationBackend {
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<Position> getCurrentPosition();
  Stream<Position> getPositionStream();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}

/// Default Android/iOS implementation backed by `geolocator`.
class GeolocatorLocationBackend implements LocationBackend {
  const GeolocatorLocationBackend();

  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  @override
  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  @override
  Future<Position> getCurrentPosition() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );
  }

  @override
  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2,
      ),
    );
  }

  @override
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  @override
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }
}

/// Manages foreground GPS permission requests, initial position acquisition,
/// live updates while the camera screen is active, and safe lifecycle cleanup.
class LocationSessionController extends ChangeNotifier {
  LocationSessionController({
    LocationBackend? backend,
    PlaceNameService? placeNameService,
    DateTime Function()? clock,
  })  : _backend = backend ?? const GeolocatorLocationBackend(),
        _placeNameService = placeNameService ?? PlaceNameService(),
        _clock = clock ?? DateTime.now;

  final LocationBackend _backend;
  final PlaceNameService _placeNameService;
  final DateTime Function() _clock;

  LocationStatus _status = LocationStatus.idle;
  LocationSnapshot? _position;
  String? _placeName;
  bool _isResolvingPlaceName = false;
  bool _geocodingFailed = false;
  String? _errorMessage;
  StreamSubscription<Position>? _subscription;

  bool _isStarting = false;
  bool _disposed = false;
  int _sessionToken = 0;
  int _geocodeToken = 0;

  LocationStatus get status => _status;
  LocationSnapshot? get position => _position;
  String? get placeName => _placeName;
  bool get isResolvingPlaceName => _isResolvingPlaceName;
  bool get geocodingFailed => _geocodingFailed;
  String? get errorMessage => _errorMessage;
  bool get isTracking => _subscription != null;

  /// Requests foreground permission (if needed), fetches an initial GPS fix,
  /// and begins receiving location updates.
  ///
  /// Avoids creating duplicate subscriptions when already active unless
  /// [force] is true.
  Future<void> start({bool force = false}) async {
    if (_disposed || _isStarting) return;
    if (!force && _subscription != null && _status == LocationStatus.active) {
      return;
    }

    _isStarting = true;
    final token = ++_sessionToken;
    _status = LocationStatus.initializing;
    _errorMessage = null;
    _safeNotify();

    try {
      await _cancelSubscription();

      final serviceEnabled = await _backend.isLocationServiceEnabled();
      if (_isStale(token)) return;
      if (!serviceEnabled) {
        _status = LocationStatus.serviceDisabled;
        _errorMessage = 'Location services are turned off.';
        return;
      }

      var permission = await _backend.checkPermission();
      if (_isStale(token)) return;

      if (permission == LocationPermission.denied) {
        permission = await _backend.requestPermission();
        if (_isStale(token)) return;
      }

      if (permission == LocationPermission.denied) {
        _status = LocationStatus.permissionDenied;
        _errorMessage = 'Location permission denied.';
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _status = LocationStatus.permissionPermanentlyDenied;
        _errorMessage =
            'Location permission is disabled in Android Settings.';
        return;
      }

      if (permission == LocationPermission.unableToDetermine) {
        _status = LocationStatus.unavailable;
        _errorMessage = 'Unable to determine location permission state.';
        return;
      }

      // Acquire a quick initial fix if available, then keep listening.
      try {
        final initial = await _backend.getCurrentPosition();
        if (_isStale(token)) return;
        _applyPosition(initial, token);
      } on TimeoutException {
        // Keep waiting on the live position stream below.
      } catch (_) {
        // Fall through to stream; if stream also fails, error handler updates state.
      }

      if (_isStale(token)) return;

      _subscription = _backend.getPositionStream().listen(
        (pos) {
          if (_isStale(token)) return;
          _applyPosition(pos, token);
        },
        onError: (Object error) {
          if (_isStale(token)) return;
          _status = LocationStatus.error;
          _errorMessage = 'GPS signal interrupted.';
          _safeNotify();
        },
      );
    } on LocationServiceDisabledException {
      if (_isStale(token)) return;
      _status = LocationStatus.serviceDisabled;
      _errorMessage = 'Location services are turned off.';
    } on PermissionDeniedException {
      if (_isStale(token)) return;
      _status = LocationStatus.permissionDenied;
      _errorMessage = 'Location permission denied.';
    } catch (_) {
      if (_isStale(token)) return;
      _status = LocationStatus.error;
      _errorMessage = 'Could not access device location.';
    } finally {
      if (token == _sessionToken) {
        _isStarting = false;
      }
      _safeNotify();
    }
  }

  void _applyPosition(Position position, int token) {
    final snapshot = _toSnapshot(position);
    _position = snapshot;
    _status = LocationStatus.active;
    _errorMessage = null;
    _safeNotify();
    _resolvePlaceName(snapshot, token);
  }

  Future<void> _resolvePlaceName(LocationSnapshot snapshot, int token) async {
    final requestToken = ++_geocodeToken;
    if (_placeName == null) {
      _isResolvingPlaceName = true;
      _safeNotify();
    }

    final resolved = await _placeNameService.resolve(
      latitude: snapshot.latitude,
      longitude: snapshot.longitude,
    );

    if (_disposed || token != _sessionToken || requestToken != _geocodeToken) {
      return;
    }

    _isResolvingPlaceName = false;
    if (resolved != null && resolved.trim().isNotEmpty) {
      _placeName = resolved.trim();
      _geocodingFailed = false;
    } else if (_placeName == null) {
      _geocodingFailed = true;
    }
    _safeNotify();
  }

  /// Ensures location starts only once automatically (avoids repeated prompts).
  Future<void> ensureStarted() async {
    if (_status == LocationStatus.idle) {
      await start();
    }
  }

  /// Opens Android's Location Settings screen (when GPS is switched off).
  Future<void> openLocationSettings() => _backend.openLocationSettings();

  /// Opens Android's App Info settings screen (when permission is permanently denied).
  Future<void> openAppSettings() => _backend.openAppSettings();

  /// Stops active location updates without discarding the last known snapshot.
  Future<void> stop() async {
    _sessionToken++;
    _isStarting = false;
    if (_status == LocationStatus.initializing) {
      _status = _position == null ? LocationStatus.idle : LocationStatus.active;
      _safeNotify();
    }
    await _cancelSubscription();
  }

  /// Responds to app lifecycle events so GPS stops promptly when backgrounded
  /// and silently checks whether settings changed upon resume (without
  /// triggering extra permission prompts).
  Future<void> handleLifecycleChange(AppLifecycleState state) async {
    if (_disposed) return;

    switch (state) {
      case AppLifecycleState.inactive:
        // Do not abort an in-flight permission prompt.
        return;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        await stop();
      case AppLifecycleState.resumed:
        if (_subscription != null || _isStarting) return;

        if (_status == LocationStatus.idle ||
            _status == LocationStatus.active ||
            _status == LocationStatus.initializing) {
          await start();
          return;
        }

        if (_status == LocationStatus.permissionDenied ||
            _status == LocationStatus.permissionPermanentlyDenied ||
            _status == LocationStatus.serviceDisabled) {
          await _resumeIfSettingsFixed();
        }
    }
  }

  Future<void> _resumeIfSettingsFixed() async {
    try {
      final serviceEnabled = await _backend.isLocationServiceEnabled();
      if (_disposed || !serviceEnabled) return;
      final permission = await _backend.checkPermission();
      if (_disposed) return;
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await start();
      }
    } catch (_) {
      // Keep current error/denied state if silent re-check fails.
    }
  }

  LocationSnapshot _toSnapshot(Position position) {
    return LocationSnapshot(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      timestamp: position.timestamp,
      receivedAt: _clock(),
    );
  }

  Future<void> _cancelSubscription() async {
    final existing = _subscription;
    _subscription = null;
    if (existing != null) {
      await existing.cancel();
    }
  }

  bool _isStale(int token) => _disposed || token != _sessionToken;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionToken++;
    final existing = _subscription;
    _subscription = null;
    if (existing != null) {
      existing.cancel();
    }
    super.dispose();
  }
}
