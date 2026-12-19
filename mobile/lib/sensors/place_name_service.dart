import 'dart:math' as math;

import 'package:geocoding/geocoding.dart' as geocoding;

/// Injectable reverse-geocoding boundary so tests never require network or
/// platform Geocoder access.
abstract class GeocodingBackend {
  Future<List<geocoding.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  );
}

/// Default Android/iOS implementation backed by `geocoding`.
class NativeGeocodingBackend implements GeocodingBackend {
  const NativeGeocodingBackend();

  @override
  Future<List<geocoding.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) {
    return geocoding.placemarkFromCoordinates(latitude, longitude);
  }
}

/// Resolves real coordinates into a concise locality/city label while avoiding
/// repeated geocoding calls for tiny GPS drift or repeated failures.
class PlaceNameService {
  PlaceNameService({
    GeocodingBackend? backend,
    this.minDistanceMeters = 250,
    this.failureCooldown = const Duration(seconds: 30),
    DateTime Function()? clock,
  })  : _backend = backend ?? const NativeGeocodingBackend(),
        _clock = clock ?? DateTime.now;

  final GeocodingBackend _backend;
  final double minDistanceMeters;
  final Duration failureCooldown;
  final DateTime Function() _clock;

  double? _lastLat;
  double? _lastLng;
  String? _lastPlaceName;
  bool _lastFailed = false;
  DateTime? _lastFailureAt;

  String? get cachedPlaceName => _lastPlaceName;

  /// Returns a cached or newly resolved locality/city label, or `null` if
  /// geocoding fails or returns no usable place name.
  Future<String?> resolve({
    required double latitude,
    required double longitude,
  }) async {
    if (_lastLat != null && _lastLng != null) {
      final movedMeters = _distanceMeters(
        _lastLat!,
        _lastLng!,
        latitude,
        longitude,
      );
      if (movedMeters < minDistanceMeters) {
        if (!_lastFailed) {
          return _lastPlaceName;
        }
        if (_lastFailureAt != null &&
            _clock().difference(_lastFailureAt!) < failureCooldown) {
          return _lastPlaceName;
        }
      }
    }

    try {
      final placemarks = await _backend.placemarkFromCoordinates(
        latitude,
        longitude,
      );
      _lastLat = latitude;
      _lastLng = longitude;

      final label =
          placemarks.isEmpty ? null : formatPlacemark(placemarks.first);
      if (label != null) {
        _lastPlaceName = label;
        _lastFailed = false;
        _lastFailureAt = null;
        return label;
      }

      _lastFailed = true;
      _lastFailureAt = _clock();
      return null;
    } catch (_) {
      _lastLat = latitude;
      _lastLng = longitude;
      _lastFailed = true;
      _lastFailureAt = _clock();
      return null;
    }
  }

  /// Formats a [geocoding.Placemark] into `"Locality, City"` or the best single field.
  static String? formatPlacemark(geocoding.Placemark place) {
    final parts = <String>[];
    final subLocality = place.subLocality?.trim() ?? '';
    final locality = place.locality?.trim() ?? '';
    final subAdmin = place.subAdministrativeArea?.trim() ?? '';
    final admin = place.administrativeArea?.trim() ?? '';

    if (subLocality.isNotEmpty) {
      parts.add(subLocality);
    }
    if (locality.isNotEmpty && !parts.contains(locality)) {
      parts.add(locality);
    } else if (parts.isEmpty && subAdmin.isNotEmpty) {
      parts.add(subAdmin);
    }
    if (parts.isEmpty && admin.isNotEmpty) {
      parts.add(admin);
    }

    if (parts.isEmpty) return null;
    return parts.take(2).join(', ');
  }

  /// Haversine great-circle distance in metres (no platform call required).
  static double _distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double degrees) => degrees * (math.pi / 180.0);
}
