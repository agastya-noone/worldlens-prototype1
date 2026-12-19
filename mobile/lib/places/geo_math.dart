import 'dart:math' as math;

/// Pure geographic calculations for distance, bearing, and human formatting.
abstract final class GeoMath {
  static const double _earthRadiusMeters = 6371000.0;

  /// Great-circle Haversine distance in metres between two coordinates.
  static double distanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final phi1 = _toRadians(lat1);
    final phi2 = _toRadians(lat2);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  /// Initial forward azimuth bearing in degrees (`0.0..<360.0`) from
  /// `(lat1, lon1)` toward `(lat2, lon2)`, where `0` is true North and `90`
  /// is East.
  static double bearingDegrees(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final phi1 = _toRadians(lat1);
    final phi2 = _toRadians(lat2);
    final dLon = _toRadians(lon2 - lon1);

    final y = math.sin(dLon) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLon);

    final rawDegrees = _toDegrees(math.atan2(y, x));
    return ((rawDegrees % 360.0) + 360.0) % 360.0;
  }

  /// Maps a bearing in degrees to one of the 8 standard cardinal directions.
  static String cardinalFromBearing(double bearingDegrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final normalized = ((bearingDegrees % 360.0) + 360.0) % 360.0;
    final index = ((normalized + 22.5) / 45.0).floor() % directions.length;
    return directions[index];
  }

  /// Formats distance in metres (`"85 m"`) or kilometres (`"1.2 km"`).
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Formats search radius cleanly (`"500 m"`, `"1 km"`, `"1.5 km"`).
  static String formatRadius(int radiusMeters) {
    if (radiusMeters < 1000) return '$radiusMeters m';
    final km = radiusMeters / 1000.0;
    return km == km.roundToDouble()
        ? '${km.toInt()} km'
        : '${km.toStringAsFixed(1)} km';
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
  static double _toDegrees(double radians) => radians * (180.0 / math.pi);
}
