import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../places/current_venue_resolver.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays the user's current recognized venue when confidently inside a known
/// geofence (e.g. `"CMR Technical Campus"`), falling back to the real
/// reverse-geocoded locality/city from [LocationSessionController].
///
/// Never fabricates or falls back to mock cities.
class LocationHeaderLabel extends StatelessWidget {
  const LocationHeaderLabel({
    super.key,
    required this.locationController,
    required this.onTapActive,
    this.currentVenueResolver = const CurrentVenueResolver(),
    this.fontSize = 12,
  });

  final LocationSessionController locationController;
  final VoidCallback onTapActive;
  final CurrentVenueResolver currentVenueResolver;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locationController,
      builder: (context, _) {
        final label = _resolveLabel(locationController, currentVenueResolver);
        final iconColor = _resolveIconColor(locationController.status);
        final onTap = _resolveTapAction(locationController);

        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.mapPin,
                size: 14,
                color: iconColor,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.body(
                    size: fontSize,
                    color: WorldLensColors.stone,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _resolveLabel(
    LocationSessionController controller,
    CurrentVenueResolver resolver,
  ) {
    switch (controller.status) {
      case LocationStatus.idle:
      case LocationStatus.initializing:
        return 'Locating…';
      case LocationStatus.active:
        final venueMatch = resolver.resolve(controller.position);
        if (venueMatch != null) {
          return venueMatch.displayName;
        }
        final place = controller.placeName;
        if (place != null && place.isNotEmpty) {
          return place;
        }
        if (controller.isResolvingPlaceName) {
          return 'Finding area…';
        }
        if (controller.geocodingFailed) {
          return 'Location active · Area unavailable';
        }
        return 'Location active';
      case LocationStatus.permissionDenied:
        return 'Location permission needed';
      case LocationStatus.permissionPermanentlyDenied:
        return 'Location blocked · Open Settings';
      case LocationStatus.serviceDisabled:
        return 'Location turned off';
      case LocationStatus.unavailable:
      case LocationStatus.error:
        return 'Location unavailable';
    }
  }

  Color _resolveIconColor(LocationStatus status) {
    switch (status) {
      case LocationStatus.active:
        return WorldLensColors.limePulse;
      case LocationStatus.idle:
      case LocationStatus.initializing:
        return WorldLensColors.stone;
      case LocationStatus.permissionDenied:
      case LocationStatus.permissionPermanentlyDenied:
      case LocationStatus.serviceDisabled:
      case LocationStatus.unavailable:
      case LocationStatus.error:
        return WorldLensColors.muted;
    }
  }

  VoidCallback _resolveTapAction(LocationSessionController controller) {
    switch (controller.status) {
      case LocationStatus.permissionDenied:
      case LocationStatus.error:
      case LocationStatus.unavailable:
        return () => controller.start(force: true);
      case LocationStatus.permissionPermanentlyDenied:
        return controller.openAppSettings;
      case LocationStatus.serviceDisabled:
        return controller.openLocationSettings;
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
        return onTapActive;
    }
  }
}
