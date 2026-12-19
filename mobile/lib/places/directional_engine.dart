import '../models/nearby_place.dart';
import '../sensors/location_session_controller.dart';
import 'geo_math.dart';

/// Configuration parameters for the compass-and-bearing directional overlay.
class DirectionalConfig {
  const DirectionalConfig({
    this.horizontalFovDegrees = 64.0,
    this.maxAccuracyMeters = 50.0,
    this.maxLocationAge = const Duration(seconds: 60),
    this.maxHeadingAge = const Duration(seconds: 15),
    this.maxVisibleMarkers = 5,
    this.maxLanes = 3,
    this.minHorizontalSeparation = 0.26,
    this.aheadThresholdDegrees = 4.0,
    this.maxDistanceMeters,
  });

  final double horizontalFovDegrees;
  final double maxAccuracyMeters;
  final Duration maxLocationAge;
  final Duration maxHeadingAge;
  final int maxVisibleMarkers;
  final int maxLanes;
  final double minHorizontalSeparation;
  final double aheadThresholdDegrees;
  final double? maxDistanceMeters;
}

/// High-level readiness of the directional engine.
enum DirectionalReadoutStatus {
  ready,
  waitingForLocation,
  poorGpsAccuracy,
  staleLocation,
  compassUnavailable,
}

enum DirectionalCue { left, ahead, right }

/// Computed directional projection for a single [NearbyPlace] within the camera FOV.
class DirectionalMarker {
  const DirectionalMarker({
    required this.place,
    required this.distanceMeters,
    required this.bearingDegrees,
    required this.relativeBearingDegrees,
    required this.normalizedHorizontalX,
    required this.laneIndex,
    required this.cue,
  });

  final NearbyPlace place;
  final double distanceMeters;
  final double bearingDegrees;
  final double relativeBearingDegrees;
  final double normalizedHorizontalX;
  final int laneIndex;
  final DirectionalCue cue;

  bool get hasAdditionalDetails =>
      place.address != null ||
      place.openingHours != null ||
      place.cuisine != null ||
      place.phone != null ||
      place.website != null;
}

/// Output frame produced by [DirectionalEngine.compute].
class DirectionalFrame {
  const DirectionalFrame({
    required this.status,
    this.markers = const [],
    this.gpsAccuracyMeters,
  });

  final DirectionalReadoutStatus status;
  final List<DirectionalMarker> markers;
  final double? gpsAccuracyMeters;
}

/// Pure compass-and-bearing projection engine.
///
/// Computes Haversine distance, geographic bearing, signed relative bearing,
/// FOV visibility, normalized horizontal screen coordinates, priority sorting,
/// and non-overlapping vertical lane assignment.
///
/// This is NOT visual object recognition and never claims exact pixel-level
/// world anchoring.
class DirectionalEngine {
  const DirectionalEngine({
    this.config = const DirectionalConfig(),
  });

  final DirectionalConfig config;

  /// Normalizes any angle difference into `[-180.0, 180.0]`.
  static double normalizeSignedAngle(double degrees) {
    final wrapped = (((degrees + 180.0) % 360.0) + 360.0) % 360.0 - 180.0;
    if (wrapped == -180.0 && degrees > 0) {
      return 180.0;
    }
    return wrapped;
  }

  /// Computes signed relative bearing (`-180.0..+180.0`) from phone heading
  /// to target geographic bearing. Negative = left, positive = right.
  static double relativeBearing(
    double targetBearingDegrees,
    double phoneHeadingDegrees,
  ) {
    return normalizeSignedAngle(targetBearingDegrees - phoneHeadingDegrees);
  }

  /// Evaluates GPS accuracy, sensor freshness, compass heading, and nearby
  /// venues to produce an ordered, overlap-protected [DirectionalFrame].
  DirectionalFrame compute({
    required LocationSnapshot? location,
    required double? headingDegrees,
    DateTime? headingUpdatedAt,
    required List<NearbyPlace> places,
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();

    if (location == null) {
      return const DirectionalFrame(
        status: DirectionalReadoutStatus.waitingForLocation,
      );
    }

    if (!location.accuracyMeters.isFinite ||
        location.accuracyMeters > config.maxAccuracyMeters) {
      return DirectionalFrame(
        status: DirectionalReadoutStatus.poorGpsAccuracy,
        gpsAccuracyMeters: location.accuracyMeters,
      );
    }

    if (currentTime.difference(location.receivedAt) > config.maxLocationAge) {
      return DirectionalFrame(
        status: DirectionalReadoutStatus.staleLocation,
        gpsAccuracyMeters: location.accuracyMeters,
      );
    }

    if (headingDegrees == null || !headingDegrees.isFinite) {
      return DirectionalFrame(
        status: DirectionalReadoutStatus.compassUnavailable,
        gpsAccuracyMeters: location.accuracyMeters,
      );
    }

    if (headingUpdatedAt != null &&
        currentTime.difference(headingUpdatedAt) > config.maxHeadingAge) {
      return DirectionalFrame(
        status: DirectionalReadoutStatus.compassUnavailable,
        gpsAccuracyMeters: location.accuracyMeters,
      );
    }

    final fov = config.horizontalFovDegrees;
    final halfFov = fov / 2.0;
    final candidates = <_DirectionalCandidate>[];

    for (final place in places) {
      if (!place.latitude.isFinite || !place.longitude.isFinite) continue;

      final distance = GeoMath.distanceMeters(
        location.latitude,
        location.longitude,
        place.latitude,
        place.longitude,
      );

      if (config.maxDistanceMeters != null &&
          distance > config.maxDistanceMeters!) {
        continue;
      }

      final bearing = GeoMath.bearingDegrees(
        location.latitude,
        location.longitude,
        place.latitude,
        place.longitude,
      );

      final relBearing = relativeBearing(bearing, headingDegrees);
      if (relBearing.abs() > halfFov) {
        continue;
      }

      final normalizedX = (0.5 + (relBearing / fov)).clamp(0.0, 1.0);
      final cue = _cueForBearing(relBearing);

      candidates.add(
        _DirectionalCandidate(
          place: place.copyWith(
            distanceMeters: distance,
            bearingDegrees: bearing,
          ),
          distanceMeters: distance,
          bearingDegrees: bearing,
          relativeBearingDegrees: relBearing,
          normalizedHorizontalX: normalizedX,
          cue: cue,
        ),
      );
    }

    // Prioritize nearest venues first; break ties by proximity to center gaze.
    candidates.sort((a, b) {
      final distanceCmp = a.distanceMeters.compareTo(b.distanceMeters);
      if (distanceCmp != 0) return distanceCmp;
      return a.relativeBearingDegrees
          .abs()
          .compareTo(b.relativeBearingDegrees.abs());
    });

    final placed = _assignLanesAndLimit(candidates);
    return DirectionalFrame(
      status: DirectionalReadoutStatus.ready,
      markers: placed,
      gpsAccuracyMeters: location.accuracyMeters,
    );
  }

  DirectionalCue _cueForBearing(double relBearing) {
    if (relBearing.abs() <= config.aheadThresholdDegrees) {
      return DirectionalCue.ahead;
    }
    return relBearing < 0 ? DirectionalCue.left : DirectionalCue.right;
  }

  List<DirectionalMarker> _assignLanesAndLimit(
    List<_DirectionalCandidate> sorted,
  ) {
    final accepted = <DirectionalMarker>[];
    final lanePositions = List.generate(config.maxLanes, (_) => <double>[]);

    for (final item in sorted) {
      if (accepted.length >= config.maxVisibleMarkers) break;

      int? chosenLane;
      for (var lane = 0; lane < config.maxLanes; lane++) {
        final hasCollision = lanePositions[lane].any(
          (x) =>
              (x - item.normalizedHorizontalX).abs() <
              config.minHorizontalSeparation,
        );
        if (!hasCollision) {
          chosenLane = lane;
          break;
        }
      }

      if (chosenLane == null) {
        // Skip lower-priority distant venue if all vertical lanes at this
        // horizontal azimuth are already occupied.
        continue;
      }

      lanePositions[chosenLane].add(item.normalizedHorizontalX);
      accepted.add(
        DirectionalMarker(
          place: item.place,
          distanceMeters: item.distanceMeters,
          bearingDegrees: item.bearingDegrees,
          relativeBearingDegrees: item.relativeBearingDegrees,
          normalizedHorizontalX: item.normalizedHorizontalX,
          laneIndex: chosenLane,
          cue: item.cue,
        ),
      );
    }

    return accepted;
  }
}

class _DirectionalCandidate {
  const _DirectionalCandidate({
    required this.place,
    required this.distanceMeters,
    required this.bearingDegrees,
    required this.relativeBearingDegrees,
    required this.normalizedHorizontalX,
    required this.cue,
  });

  final NearbyPlace place;
  final double distanceMeters;
  final double bearingDegrees;
  final double relativeBearingDegrees;
  final double normalizedHorizontalX;
  final DirectionalCue cue;
}
