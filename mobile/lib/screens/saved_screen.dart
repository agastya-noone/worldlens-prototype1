import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/nearby_place_card.dart';
import '../widgets/nearby_place_sheet.dart';

/// Saved destination displaying user-bookmarked real venues persisted locally.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.onBrowseHome,
    this.appStateOverride,
  });

  final VoidCallback onBrowseHome;
  final WorldLensAppState? appStateOverride;

  @override
  Widget build(BuildContext context) {
    final appState = appStateOverride ?? WorldLensStateScope.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 112;

    return ColoredBox(
      color: WorldLensColors.obsidian,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          appState,
          appState.locationController,
        ]),
        builder: (context, _) {
          final savedVenues = appState.savedVenues;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 24,
              20,
              bottomPadding,
            ),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: [
              Text(
                'Saved',
                style: WorldLensTypography.display(
                  size: 28,
                  weight: FontWeight.w600,
                  letterSpacing: -0.025,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Venues you bookmarked from Explore or WorldLens Camera.',
                style: WorldLensTypography.body(
                  size: 14,
                  color: WorldLensColors.stone,
                ),
              ),
              const SizedBox(height: 24),
              if (savedVenues.isEmpty)
                Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: WorldLensColors.charcoal,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: WorldLensColors.borderDefault),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        LucideIcons.bookmark,
                        size: 28,
                        color: WorldLensColors.muted,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No saved venues yet',
                        style: WorldLensTypography.display(
                          size: 18,
                          weight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap the bookmark icon on any nearby cafe, shop, or park to save it for later.',
                        textAlign: TextAlign.center,
                        style: WorldLensTypography.body(
                          size: 14,
                          color: WorldLensColors.stone,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: onBrowseHome,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(160, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Discover Venues'),
                      ),
                    ],
                  ),
                )
              else
                for (final venue in savedVenues) ...[
                  NearbyPlaceCard(
                    place: venue,
                    isSaved: true,
                    onToggleSave: () => appState.toggleSaveVenue(venue),
                    onTap: () => showNearbyPlaceDetailSheet(context, venue),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}
