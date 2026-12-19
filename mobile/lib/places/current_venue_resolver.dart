import '../data/verified_venues.dart';
import '../sensors/location_session_controller.dart';
import 'geo_math.dart';

/// How the user's current venue was identified.
enum VenueMatchMethod {
  /// User GPS fix is confidently inside a known venue geofence.
  geofence,

  /// On-device camera signage text matched a known alias and was confirmed by
  /// GPS proximity.
  visualSignageAndGps,
}

/// Result of resolving the user's current recognized venue.
class CurrentVenueMatch {
  const CurrentVenueMatch({
    required this.venue,
    required this.distanceMeters,
    required this.accuracyMeters,
    required this.confidence,
    required this.method,
  });

  final VerifiedVenueRecord venue;
  final double distanceMeters;
  final double accuracyMeters;

  /// Normalized confidence score in `[0.0, 1.0]`.
  final double confidence;
  final VenueMatchMethod method;

  /// Convenience label for display headers (e.g. `"CMR Technical Campus"`).
  String get displayName => venue.officialName;
}

/// Resolves whether the user is currently inside a known verified venue
/// geofence, considering both distance and GPS accuracy so users in the
/// surrounding locality are never falsely matched.
class CurrentVenueResolver {
  const CurrentVenueResolver({
    this.venueCatalog = const VerifiedVenueCatalog(),
    this.maxAcceptableAccuracyMeters = 100.0,
    this.minConfidence = 0.55,
  });

  final VerifiedVenueCatalog venueCatalog;

  /// Fixes with worse horizontal accuracy than this are rejected for geofence
  /// venue identification and fall back to locality-level reverse geocoding.
  final double maxAcceptableAccuracyMeters;

  /// Minimum confidence required to display a recognized venue instead of the
  /// reverse-geocoded locality label.
  final double minConfidence;

  /// Returns the highest-confidence [CurrentVenueMatch] if the user is inside a
  /// known venue geofence, or `null` to fall back to locality/city.
  CurrentVenueMatch? resolve(LocationSnapshot? snapshot) {
    if (snapshot == null) return null;
    if (!snapshot.latitude.isFinite ||
        !snapshot.longitude.isFinite ||
        !snapshot.accuracyMeters.isFinite) {
      return null;
    }
    if (snapshot.accuracyMeters < 0 ||
        snapshot.accuracyMeters > maxAcceptableAccuracyMeters) {
      return null;
    }

    CurrentVenueMatch? best;

    for (final venue in venueCatalog.venues) {
      final distance = GeoMath.distanceMeters(
        snapshot.latitude,
        snapshot.longitude,
        venue.latitude,
        venue.longitude,
      );

      // Tighten allowed radius slightly when GPS accuracy is coarse so a fix
      // outside the campus boundary does not falsely trigger inside match.
      final accuracyMargin = (snapshot.accuracyMeters * 0.25).clamp(0.0, 35.0);
      final effectiveRadius =
          (venue.geofenceRadiusMeters - accuracyMargin).clamp(50.0, double.infinity);

      if (distance > effectiveRadius) {
        continue;
      }

      // Distance score: 1.0 at center, decaying smoothly to 0.5 at boundary.
      final distanceScore =
          1.0 - (distance / venue.geofenceRadiusMeters).clamp(0.0, 1.0) * 0.5;
      // Accuracy score: 1.0 for <= 10 m, decaying to 0.4 at maxAcceptableAccuracy.
      final accuracyRatio =
          ((snapshot.accuracyMeters - 10.0) / (maxAcceptableAccuracyMeters - 10.0))
              .clamp(0.0, 1.0);
      final accuracyScore = 1.0 - accuracyRatio * 0.6;

      final confidence = (distanceScore * 0.65 + accuracyScore * 0.35).clamp(
        0.0,
        1.0,
      );

      if (confidence < minConfidence) continue;

      if (best == null || confidence > best.confidence) {
        best = CurrentVenueMatch(
          venue: venue,
          distanceMeters: distance,
          accuracyMeters: snapshot.accuracyMeters,
          confidence: confidence,
          method: VenueMatchMethod.geofence,
        );
      }
    }

    return best;
  }
}
