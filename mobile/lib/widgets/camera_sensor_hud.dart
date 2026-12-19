import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../sensors/compass_session_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Compact, frosted-glass GPS + compass status HUD overlaid inside the
/// WorldLens viewfinder.
///
/// Subscribes directly to [locationController] and [compassController] via
/// [ListenableBuilder] so high-frequency sensor updates rebuild only this pill
/// rather than the surrounding `CameraPreview`.
class CameraSensorHud extends StatelessWidget {
  const CameraSensorHud({
    super.key,
    required this.locationController,
    required this.compassController,
  });

  final LocationSessionController locationController;
  final CompassSessionController compassController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([locationController, compassController]),
      builder: (context, _) {
        final gpsColor = _gpsIndicatorColor(locationController.status);
        final gpsText = _gpsStatusText(locationController);
        final action = _gpsAction(locationController);
        final compassText = _compassStatusText(compassController);

        return LayoutBuilder(
          builder: (context, constraints) {
            final gpsSection = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: gpsColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    gpsText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WorldLensTypography.mono(
                      size: 11,
                      weight: FontWeight.w500,
                      color: locationController.status == LocationStatus.active
                          ? WorldLensColors.warmWhite
                          : WorldLensColors.stone,
                    ),
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: action.onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: WorldLensColors.limeDim,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              WorldLensColors.limePulse.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        action.label,
                        style: WorldLensTypography.body(
                          size: 10,
                          weight: FontWeight.w600,
                          color: WorldLensColors.limePulse,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );

            final compassSection = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.compass,
                  size: 13,
                  color: compassController.status == CompassStatus.active
                      ? WorldLensColors.limePulse
                      : WorldLensColors.muted,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    compassText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WorldLensTypography.mono(
                      size: 11,
                      weight: FontWeight.w500,
                      color: compassController.status == CompassStatus.active
                          ? WorldLensColors.warmWhite
                          : WorldLensColors.stone,
                    ),
                  ),
                ),
              ],
            );

            final useCompactWrap = constraints.maxWidth < 320;

            return ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: WorldLensColors.obsidian.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: WorldLensColors.borderGlass),
                  ),
                  child: useCompactWrap
                      ? Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [gpsSection, compassSection],
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: gpsSection),
                            Container(
                              width: 1,
                              height: 14,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              color: WorldLensColors.borderElevated,
                            ),
                            compassSection,
                          ],
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _gpsIndicatorColor(LocationStatus status) {
    switch (status) {
      case LocationStatus.active:
        return WorldLensColors.limePulse;
      case LocationStatus.initializing:
        return WorldLensColors.softText;
      case LocationStatus.permissionDenied:
      case LocationStatus.permissionPermanentlyDenied:
      case LocationStatus.serviceDisabled:
      case LocationStatus.error:
        return WorldLensColors.error;
      case LocationStatus.idle:
      case LocationStatus.unavailable:
        return WorldLensColors.muted;
    }
  }

  String _gpsStatusText(LocationSessionController controller) {
    switch (controller.status) {
      case LocationStatus.active:
        final pos = controller.position;
        if (pos == null) return 'GPS active';
        final accuracy = pos.accuracyMeters.round();
        return 'GPS ±${accuracy}m';
      case LocationStatus.initializing:
        return 'GPS locating…';
      case LocationStatus.permissionDenied:
        return 'GPS denied';
      case LocationStatus.permissionPermanentlyDenied:
        return 'GPS blocked';
      case LocationStatus.serviceDisabled:
        return 'GPS off';
      case LocationStatus.unavailable:
        return 'GPS N/A';
      case LocationStatus.error:
        return 'GPS error';
      case LocationStatus.idle:
        return 'GPS idle';
    }
  }

  _HudAction? _gpsAction(LocationSessionController controller) {
    switch (controller.status) {
      case LocationStatus.permissionDenied:
      case LocationStatus.error:
        return _HudAction(
          label: 'Retry',
          onTap: () => controller.start(force: true),
        );
      case LocationStatus.permissionPermanentlyDenied:
        return _HudAction(
          label: 'Settings',
          onTap: controller.openAppSettings,
        );
      case LocationStatus.serviceDisabled:
        return _HudAction(
          label: 'Turn on',
          onTap: controller.openLocationSettings,
        );
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
      case LocationStatus.unavailable:
        return null;
    }
  }

  String _compassStatusText(CompassSessionController controller) {
    switch (controller.status) {
      case CompassStatus.active:
        final heading = controller.headingDegrees;
        final cardinal = controller.cardinalDirection;
        if (heading == null || cardinal == null) return 'Compass N/A';
        return '$heading° $cardinal';
      case CompassStatus.listening:
        return 'Compass…';
      case CompassStatus.unavailable:
      case CompassStatus.error:
        return 'Compass N/A';
      case CompassStatus.idle:
        return '—';
    }
  }
}

class _HudAction {
  const _HudAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;
}
