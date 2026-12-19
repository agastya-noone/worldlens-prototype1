import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/nearby_place.dart';
import '../places/venue_action_launcher.dart';
import '../places/venue_intelligence_repository.dart';
import '../screens/venue_details_screen.dart';

/// Opens the dedicated [VenueDetailsScreen] from Explore, Home, Saved, or
/// live Camera directional markers.
Future<void> showNearbyPlaceDetailSheet(
  BuildContext context,
  NearbyPlace place, {
  WorldLensAppState? appState,
  VenueIntelligenceRepository? intelligenceRepository,
  VenueActionLauncher? actionLauncher,
}) {
  final resolvedState = appState ?? WorldLensStateScope.maybeOf(context);
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => VenueDetailsScreen(
        place: place,
        appState: resolvedState,
        intelligenceRepository: intelligenceRepository,
        actionLauncher: actionLauncher,
      ),
    ),
  );
}
