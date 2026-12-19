import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/nearby_place.dart';
import '../places/directional_engine.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_controller.dart';
import '../sensors/compass_session_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import 'nearby_place_icon.dart';

/// Renders minimal floating directional venue cards over the live camera
/// preview using compass heading + GPS coordinates + bearing math.
///
/// Rebuilds independently of `CameraPreview` via [ListenableBuilder].
class CameraDirectionalOverlay extends StatelessWidget {
  const CameraDirectionalOverlay({
    super.key,
    required this.locationController,
    required this.compassController,
    required this.nearbyPlacesController,
    required this.onSelectPlace,
    this.engine = const DirectionalEngine(),
    this.clock,
  });

  final LocationSessionController locationController;
  final CompassSessionController compassController;
  final NearbyPlacesController nearbyPlacesController;
  final ValueChanged<NearbyPlace> onSelectPlace;
  final DirectionalEngine engine;
  final DateTime Function()? clock;

  static const double _cardWidth = 158.0;
  static const double _laneHeight = 72.0;
  static const double _horizontalMargin = 12.0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        locationController,
        compassController,
        nearbyPlacesController,
      ]),
      builder: (context, _) {
        final frame = engine.compute(
          location: locationController.position,
          headingDegrees: compassController.smoothedHeadingDegrees ??
              compassController.headingDegrees?.toDouble(),
          headingUpdatedAt: compassController.lastUpdatedAt,
          places: nearbyPlacesController.allPlaces,
          now: (clock ?? DateTime.now)(),
        );

        final statusMessage = _statusNotice(
          frame,
          nearbyPlacesController,
        );

        final disableAnimations = MediaQuery.disableAnimationsOf(context);
        return LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final maxHeight = constraints.maxHeight;
            final effectiveCardWidth =
                maxWidth < (_cardWidth + _horizontalMargin * 2)
                    ? (maxWidth - _horizontalMargin * 2).clamp(110.0, _cardWidth)
                    : _cardWidth;
            final usableSpan =
                (maxWidth - effectiveCardWidth - (_horizontalMargin * 2))
                    .clamp(0.0, double.infinity);

            return Stack(
              fit: StackFit.expand,
              children: [
                if (frame.status == DirectionalReadoutStatus.ready)
                  for (final marker in frame.markers)
                    if ((marker.laneIndex + 1) * _laneHeight <= maxHeight)
                      AnimatedPositioned(
                        key: ValueKey(marker.place.id),
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 120),
                        curve: Curves.easeOutCubic,
                        left: _horizontalMargin +
                            (marker.normalizedHorizontalX * usableSpan),
                        top: _laneTopOffset(marker.laneIndex, maxHeight),
                        width: effectiveCardWidth,
                        child: _DirectionalMarkerCard(
                          marker: marker,
                          onTap: () => onSelectPlace(marker.place),
                        ),
                      ),

                // Quiet status / guidance banner when markers are hidden or empty
                if (statusMessage != null)
                  Align(
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _QuietOverlayBanner(
                        message: statusMessage.$1,
                        subtitle: statusMessage.$2,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  double _laneTopOffset(int laneIndex, double maxHeight) {
    final totalBlockHeight = engine.config.maxLanes * _laneHeight;
    final startTop = ((maxHeight - totalBlockHeight) * 0.42).clamp(8.0, maxHeight);
    return (startTop + (laneIndex * _laneHeight))
        .clamp(4.0, (maxHeight - 66.0).clamp(4.0, maxHeight));
  }

  (String, String?)? _statusNotice(
    DirectionalFrame frame,
    NearbyPlacesController placesController,
  ) {
    switch (frame.status) {
      case DirectionalReadoutStatus.waitingForLocation:
        return null;
      case DirectionalReadoutStatus.poorGpsAccuracy:
        final acc = frame.gpsAccuracyMeters?.round();
        return (
          acc != null
              ? 'Waiting for better GPS (±${acc}m)'
              : 'Waiting for accurate GPS',
          'Directional markers pause when GPS accuracy is over ${engine.config.maxAccuracyMeters.round()} m.',
        );
      case DirectionalReadoutStatus.staleLocation:
        return (
          'GPS reading is outdated',
          'Waiting for a fresh position fix before placing markers.',
        );
      case DirectionalReadoutStatus.compassUnavailable:
        return (
          'Compass unavailable',
          'Directional markers require a working compass sensor.',
        );
      case DirectionalReadoutStatus.ready:
        if (frame.markers.isEmpty &&
            placesController.status == NearbyPlacesStatus.loaded &&
            placesController.allPlaces.isNotEmpty) {
          return (
            'Turn phone to scan nearby places',
            '${placesController.allPlaces.length} places discovered within ${GeoMath.formatRadius(placesController.radiusMeters)}',
          );
        }
        return null;
    }
  }
}

class _DirectionalMarkerCard extends StatelessWidget {
  const _DirectionalMarkerCard({
    required this.marker,
    required this.onTap,
  });

  final DirectionalMarker marker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = marker.place;
    final angleAbs = marker.relativeBearingDegrees.abs().round();
    final directionLabel = switch (marker.cue) {
      DirectionalCue.ahead => 'Ahead',
      DirectionalCue.left => '$angleAbs° L',
      DirectionalCue.right => '$angleAbs° R',
    };
    final directionIcon = switch (marker.cue) {
      DirectionalCue.ahead => LucideIcons.arrowUp,
      DirectionalCue.left => LucideIcons.arrowUpLeft,
      DirectionalCue.right => LucideIcons.arrowUpRight,
    };

    // Avoid per-card BackdropFilter blurs over moving hardware CameraPreview
    // surfaces to preserve smooth 60fps Android rendering.
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: WorldLensColors.obsidian.withValues(alpha: 0.86),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: marker.cue == DirectionalCue.ahead
                    ? WorldLensColors.limePulse.withValues(alpha: 0.75)
                    : WorldLensColors.borderElevated,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x73000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      iconForPlaceCategory(place.category),
                      size: 13,
                      color: WorldLensColors.limePulse,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WorldLensTypography.display(
                          size: 12,
                          weight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                    if (marker.hasAdditionalDetails) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        LucideIcons.chevronRight,
                        size: 12,
                        color: WorldLensColors.stone,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${place.rawCategoryLabel} · ${GeoMath.formatDistance(marker.distanceMeters)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WorldLensTypography.mono(
                          size: 10,
                          color: WorldLensColors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      directionIcon,
                      size: 11,
                      color: marker.cue == DirectionalCue.ahead
                          ? WorldLensColors.limePulse
                          : WorldLensColors.stone,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      directionLabel,
                      style: WorldLensTypography.mono(
                        size: 10,
                        weight: FontWeight.w500,
                        color: marker.cue == DirectionalCue.ahead
                            ? WorldLensColors.limePulse
                            : WorldLensColors.stone,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuietOverlayBanner extends StatelessWidget {
  const _QuietOverlayBanner({
    required this.message,
    this.subtitle,
  });

  final String message;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: WorldLensColors.obsidian.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: WorldLensColors.borderGlass),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: WorldLensTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: WorldLensColors.warmWhite,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: WorldLensTypography.body(
                    size: 11,
                    color: WorldLensColors.stone,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
