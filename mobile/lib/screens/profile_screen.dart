import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/user_preferences.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/location_header_label.dart';

/// User profile, locally persisted discovery preferences, and live stats.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onOpenCamera,
    this.onOpenExplore,
    this.appStateOverride,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback? onOpenExplore;
  final WorldLensAppState? appStateOverride;

  Future<void> _openPreferencesSheet(
    BuildContext context,
    WorldLensAppState appState,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: WorldLensColors.charcoal,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: WorldLensColors.borderElevated),
      ),
      builder: (_) => _PreferencesSheetContent(appState: appState),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = appStateOverride ?? WorldLensStateScope.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 112;

    return ColoredBox(
      color: WorldLensColors.obsidian,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          appState,
          appState.nearbyPlacesController,
        ]),
        builder: (context, _) {
          final prefs = appState.preferences;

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
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C2018),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: WorldLensColors.limePulse.withValues(alpha: 0.35),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      prefs.initials,
                      style: WorldLensTypography.display(
                        size: 20,
                        weight: FontWeight.w600,
                        color: WorldLensColors.limePulse,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prefs.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: WorldLensTypography.display(
                            size: 22,
                            weight: FontWeight.w600,
                            letterSpacing: -0.02,
                          ),
                        ),
                        const SizedBox(height: 4),
                        LocationHeaderLabel(
                          locationController: appState.locationController,
                          onTapActive: onOpenExplore ??
                              () => appState.locationController
                                  .start(force: true),
                          fontSize: 13,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: const BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(color: WorldLensColors.borderStrong),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ProfileStat(
                        value: '${appState.savedCount}',
                        label: 'Saved venues',
                      ),
                    ),
                    Expanded(
                      child: _ProfileStat(
                        value:
                            '${appState.nearbyPlacesController.allPlaces.length}',
                        label: 'Places nearby',
                      ),
                    ),
                    Expanded(
                      child: _ProfileStat(
                        value: GeoMath.formatRadius(
                          appState.nearbyPlacesController.radiusMeters,
                        ),
                        label: 'Search radius',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Discovery & controls',
                style: WorldLensTypography.display(
                  size: 18,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: WorldLensColors.charcoal,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: WorldLensColors.borderDefault),
                ),
                child: Column(
                  children: [
                    _ActionTile(
                      icon: LucideIcons.scan,
                      iconColor: WorldLensColors.limePulse,
                      title: 'Launch WorldLens View',
                      subtitle: 'Open live camera & directional markers',
                      onTap: onOpenCamera,
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: LucideIcons.slidersHorizontal,
                      iconColor: WorldLensColors.warmWhite,
                      title: 'Discovery Preferences',
                      subtitle:
                          'Radius ${GeoMath.formatRadius(prefs.defaultRadiusMeters)} · FOV ${prefs.directionalFovDegrees.round()}°',
                      onTap: () => _openPreferencesSheet(context, appState),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: LucideIcons.refreshCw,
                      iconColor: WorldLensColors.stone,
                      title: 'Clear Discovery Cache',
                      subtitle: 'Force fresh OpenStreetMap lookup next refresh',
                      onTap: () {
                        appState.clearDiscoveryCache();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nearby places cache cleared.'),
                          ),
                        );
                      },
                    ),
                    if (appState.savedCount > 0) ...[
                      const Divider(height: 1),
                      _ActionTile(
                        icon: LucideIcons.trash2,
                        iconColor: WorldLensColors.error,
                        title: 'Clear Saved Venues',
                        subtitle:
                            'Remove all ${appState.savedCount} locally bookmarked venues',
                        onTap: () async {
                          await appState.clearSavedVenues();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Saved venues cleared.'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'WorldLens native Flutter app. Nearby places are sourced live '
                'from OpenStreetMap contributors. Event and offer feeds will '
                'activate when the Serverpod backend is connected.',
                style: WorldLensTypography.body(
                  size: 12,
                  color: WorldLensColors.muted,
                  height: 1.55,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF22261E),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: WorldLensTypography.body(
                        size: 14,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: WorldLensTypography.body(
                        size: 12,
                        color: WorldLensColors.stone,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: WorldLensColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? WorldLensColors.limePulse
              : WorldLensColors.surfaceInput,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? null
              : Border.all(color: WorldLensColors.borderDefault),
        ),
        child: Text(
          label,
          style: WorldLensTypography.mono(
            size: 12,
            weight: FontWeight.w500,
            color:
                selected ? WorldLensColors.obsidian : WorldLensColors.stone,
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: WorldLensTypography.mono(
            size: 22,
            weight: FontWeight.w500,
            color: WorldLensColors.warmWhite,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: WorldLensTypography.body(
            size: 12,
            color: WorldLensColors.stone,
          ),
        ),
      ],
    );
  }
}

class _PreferencesSheetContent extends StatefulWidget {
  const _PreferencesSheetContent({required this.appState});

  final WorldLensAppState appState;

  @override
  State<_PreferencesSheetContent> createState() =>
      _PreferencesSheetContentState();
}

class _PreferencesSheetContentState extends State<_PreferencesSheetContent> {
  late final TextEditingController _nameController;
  late int _selectedRadius;
  late double _selectedFov;

  @override
  void initState() {
    super.initState();
    final current = widget.appState.preferences;
    _nameController = TextEditingController(text: current.displayName);
    _selectedRadius = current.defaultRadiusMeters;
    _selectedFov = current.directionalFovDegrees;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        viewInsets + (bottomPad > 16 ? bottomPad : 16) + 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: WorldLensColors.borderElevated,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Discovery preferences',
            style: WorldLensTypography.display(
              size: 20,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Display name',
            style: WorldLensTypography.body(
              size: 12,
              color: WorldLensColors.stone,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            style: WorldLensTypography.body(
              size: 14,
              color: WorldLensColors.warmWhite,
            ),
            decoration: const InputDecoration(
              hintText: UserPreferences.defaultDisplayName,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Default search radius',
            style: WorldLensTypography.body(
              size: 12,
              color: WorldLensColors.stone,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final r in NearbyPlacesController.availableRadiiMeters)
                _ChoicePill(
                  label: GeoMath.formatRadius(r),
                  selected: _selectedRadius == r,
                  onTap: () => setState(() => _selectedRadius = r),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Camera directional field of view',
            style: WorldLensTypography.body(
              size: 12,
              color: WorldLensColors.stone,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final fov in const [50.0, 64.0, 80.0])
                _ChoicePill(
                  label: '${fov.round()}°',
                  selected: _selectedFov == fov,
                  onTap: () => setState(() => _selectedFov = fov),
                ),
            ],
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () async {
              final trimmed = _nameController.text.trim();
              await widget.appState.updatePreferences(
                UserPreferences(
                  displayName: trimmed.isNotEmpty
                      ? trimmed
                      : UserPreferences.defaultDisplayName,
                  defaultRadiusMeters: _selectedRadius,
                  directionalFovDegrees: _selectedFov,
                ),
              );
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Save Preferences'),
          ),
        ],
      ),
    );
  }
}
