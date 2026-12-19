import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/nearby_place.dart';
import '../places/current_venue_resolver.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/location_header_label.dart';
import '../widgets/nearby_place_card.dart';
import '../widgets/nearby_place_icon.dart';
import '../widgets/nearby_place_sheet.dart';

/// Live nearby-places discovery screen backed by [NearbyPlacesController] and
/// the single shared [LocationSessionController].
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onOpenCamera,
    required this.onGoHome,
    this.nearbyPlacesController,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback onGoHome;

  /// Optional injected controller for isolated widget testing.
  final NearbyPlacesController? nearbyPlacesController;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  NearbyPlacesController? _controller;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    _controller = widget.nearbyPlacesController ??
        WorldLensStateScope.of(context).nearbyPlacesController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller?.ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    final appState = WorldLensStateScope.maybeOf(context);

    final bottomPadding = MediaQuery.paddingOf(context).bottom + 112;

    return ColoredBox(
      color: WorldLensColors.obsidian,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          controller,
          controller.locationController,
          ?appState,
        ]),
        builder: (context, _) {
          final filtered = controller.filteredPlaces;
          final locationStatus = controller.locationController.status;
          final isLoading = controller.status == NearbyPlacesStatus.loading;

          return RefreshIndicator(
            color: WorldLensColors.limePulse,
            backgroundColor: WorldLensColors.charcoal,
            onRefresh: controller.refresh,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Real GPS locality + Quick Refresh & Camera actions
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    LocationHeaderLabel(
                                      locationController:
                                          controller.locationController,
                                      currentVenueResolver:
                                          appState?.currentVenueResolver ??
                                              const CurrentVenueResolver(),
                                      onTapActive: controller.refresh,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Nearby places',
                                      style: WorldLensTypography.display(
                                        size: 28,
                                        weight: FontWeight.w600,
                                        height: 1.1,
                                        letterSpacing: -0.025,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _CompactIconAction(
                                    icon: LucideIcons.refreshCw,
                                    tooltip: 'Refresh nearby places',
                                    spinning: isLoading,
                                    onTap:
                                        isLoading ? null : controller.refresh,
                                  ),
                                  const SizedBox(width: 8),
                                  _CompactIconAction(
                                    icon: LucideIcons.scan,
                                    tooltip: 'Open WorldLens camera',
                                    highlight: true,
                                    onTap: widget.onOpenCamera,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Search Radius Selector & Live Count
                          _RadiusAndSummaryBar(controller: controller),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                // Category Filters
                SliverToBoxAdapter(
                  child: _NearbyCategoryStrip(controller: controller),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 22)),
                // Body State Machine
                ..._buildBodySlivers(
                  context,
                  controller: controller,
                  locationStatus: locationStatus,
                  filtered: filtered,
                ),
                // OpenStreetMap Attribution Footer
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, bottomPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${controller.attribution} · Live OpenStreetMap data via Overpass API.',
                          style: WorldLensTypography.body(
                            size: 11,
                            color: WorldLensColors.muted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context, {
    required NearbyPlacesController controller,
    required LocationStatus locationStatus,
    required List<NearbyPlace> filtered,
  }) {
    // Handle unavailable/denied GPS before showing API empty/error states
    if (controller.locationController.position == null) {
      if (locationStatus == LocationStatus.permissionDenied ||
          locationStatus == LocationStatus.permissionPermanentlyDenied ||
          locationStatus == LocationStatus.serviceDisabled ||
          locationStatus == LocationStatus.unavailable ||
          locationStatus == LocationStatus.error) {
        return [
          SliverToBoxAdapter(
            child: _ExploreStateCard(
              icon: LucideIcons.mapPinOff,
              title: _locationIssueTitle(locationStatus),
              message: _locationIssueMessage(locationStatus),
              buttonLabel: _locationActionLabel(locationStatus),
              onAction: () => _handleLocationAction(
                controller.locationController,
                locationStatus,
              ),
              secondaryLabel: 'Back to Home',
              onSecondary: widget.onGoHome,
            ),
          ),
        ];
      }

      return [
        const SliverToBoxAdapter(
          child: _ExploreLoadingCard(
            message: 'Acquiring your GPS position...',
          ),
        ),
      ];
    }

    switch (controller.status) {
      case NearbyPlacesStatus.idle:
      case NearbyPlacesStatus.waitingForLocation:
      case NearbyPlacesStatus.loading:
        return [
          SliverToBoxAdapter(
            child: _ExploreLoadingCard(
              message:
                  'Searching OpenStreetMap within ${GeoMath.formatRadius(controller.radiusMeters)}...',
            ),
          ),
        ];

      case NearbyPlacesStatus.error:
        return [
          SliverToBoxAdapter(
            child: _ExploreStateCard(
              icon: LucideIcons.wifiOff,
              title: 'Could Not Load Places',
              message: controller.errorMessage ??
                  'Unable to reach OpenStreetMap right now.',
              buttonLabel: 'Retry',
              onAction: controller.refresh,
            ),
          ),
        ];

      case NearbyPlacesStatus.empty:
        return [
          SliverToBoxAdapter(
            child: _ExploreStateCard(
              icon: LucideIcons.compass,
              title: 'No places found nearby',
              message:
                  'OpenStreetMap returned no listed cafes, shops, or venues within ${GeoMath.formatRadius(controller.radiusMeters)}.',
              buttonLabel: controller.radiusMeters < 2000
                  ? 'Expand to 2 km'
                  : 'Refresh',
              onAction: controller.radiusMeters < 2000
                  ? () => controller.setRadius(2000)
                  : controller.refresh,
            ),
          ),
        ];

      case NearbyPlacesStatus.loaded:
        if (filtered.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: _ExploreStateCard(
                icon: iconForPlaceCategory(controller.selectedCategory),
                title: 'No ${controller.selectedCategory.label.toLowerCase()} nearby',
                message:
                    'No ${controller.selectedCategory.label.toLowerCase()} found within ${GeoMath.formatRadius(controller.radiusMeters)}. Try another category or expand the radius.',
                buttonLabel: 'Show All (${controller.allPlaces.length})',
                onAction: () =>
                    controller.setCategory(NearbyPlaceCategory.all),
              ),
            ),
          ];
        }

        final appState = WorldLensStateScope.maybeOf(context);
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final place = filtered[index];
                return NearbyPlaceCard(
                  place: place,
                  isSaved: appState?.isVenueSaved(place.id) ?? false,
                  onToggleSave: appState == null
                      ? null
                      : () => appState.toggleSaveVenue(place),
                  onTap: () => showNearbyPlaceDetailSheet(context, place),
                );
              },
            ),
          ),
        ];
    }
  }

  String _locationIssueTitle(LocationStatus status) {
    switch (status) {
      case LocationStatus.permissionDenied:
        return 'Location Permission Needed';
      case LocationStatus.permissionPermanentlyDenied:
        return 'Location Disabled in Settings';
      case LocationStatus.serviceDisabled:
        return 'Location Services Off';
      case LocationStatus.unavailable:
      case LocationStatus.error:
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
        return 'Location Unavailable';
    }
  }

  String _locationIssueMessage(LocationStatus status) {
    switch (status) {
      case LocationStatus.permissionDenied:
        return 'Grant foreground location access to discover real venues near you.';
      case LocationStatus.permissionPermanentlyDenied:
        return 'Enable location access in Android Settings to discover nearby places.';
      case LocationStatus.serviceDisabled:
        return 'Turn on GPS / Location services on your phone to search nearby places.';
      case LocationStatus.unavailable:
      case LocationStatus.error:
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
        return 'Could not determine your GPS coordinates. Please try again.';
    }
  }

  String _locationActionLabel(LocationStatus status) {
    switch (status) {
      case LocationStatus.permissionDenied:
        return 'Allow Location';
      case LocationStatus.permissionPermanentlyDenied:
        return 'Open Settings';
      case LocationStatus.serviceDisabled:
        return 'Turn On Location';
      case LocationStatus.unavailable:
      case LocationStatus.error:
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
        return 'Retry';
    }
  }

  Future<void> _handleLocationAction(
    LocationSessionController location,
    LocationStatus status,
  ) async {
    switch (status) {
      case LocationStatus.permissionPermanentlyDenied:
        await location.openAppSettings();
      case LocationStatus.serviceDisabled:
        await location.openLocationSettings();
      case LocationStatus.permissionDenied:
      case LocationStatus.unavailable:
      case LocationStatus.error:
      case LocationStatus.idle:
      case LocationStatus.initializing:
      case LocationStatus.active:
        await location.start(force: true);
    }
  }
}

class _RadiusAndSummaryBar extends StatelessWidget {
  const _RadiusAndSummaryBar({required this.controller});

  final NearbyPlacesController controller;

  @override
  Widget build(BuildContext context) {
    final total = controller.filteredPlaces.length;
    final statusLabel = controller.status == NearbyPlacesStatus.loaded
        ? '$total found'
        : 'Radius';

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (final radius
                    in NearbyPlacesController.availableRadiiMeters) ...[
                  _RadiusPill(
                    label: GeoMath.formatRadius(radius),
                    selected: controller.radiusMeters == radius,
                    onTap: () => controller.setRadius(radius),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          statusLabel,
          style: WorldLensTypography.mono(
            size: 12,
            color: controller.status == NearbyPlacesStatus.loaded
                ? WorldLensColors.limePulse
                : WorldLensColors.stone,
          ),
        ),
      ],
    );
  }
}

class _RadiusPill extends StatelessWidget {
  const _RadiusPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? WorldLensColors.limeDim
                : WorldLensColors.surfaceInput,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? WorldLensColors.limePulse.withValues(alpha: 0.45)
                  : WorldLensColors.borderDefault,
            ),
          ),
          child: Text(
            label,
            style: WorldLensTypography.mono(
              size: 11,
              weight: FontWeight.w500,
              color: selected
                  ? WorldLensColors.limePulse
                  : WorldLensColors.stone,
            ),
          ),
        ),
      ),
    );
  }
}

class _NearbyCategoryStrip extends StatelessWidget {
  const _NearbyCategoryStrip({required this.controller});

  final NearbyPlacesController controller;

  @override
  Widget build(BuildContext context) {
    final counts = <NearbyPlaceCategory, int>{};
    for (final place in controller.allPlaces) {
      counts[place.category] = (counts[place.category] ?? 0) + 1;
    }

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: NearbyPlaceCategory.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = NearbyPlaceCategory.values[index];
          final active = controller.selectedCategory == category;
          final count = category == NearbyPlaceCategory.all
              ? controller.allPlaces.length
              : (counts[category] ?? 0);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => controller.setCategory(category),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: active
                      ? WorldLensColors.limePulse
                      : WorldLensColors.surfaceInput,
                  borderRadius: BorderRadius.circular(12),
                  border: active
                      ? null
                      : Border.all(color: WorldLensColors.borderDefault),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconForPlaceCategory(category),
                      size: 14,
                      color: active
                          ? WorldLensColors.obsidian
                          : WorldLensColors.stone,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      count > 0 ? '${category.label} ($count)' : category.label,
                      style: WorldLensTypography.body(
                        size: 13,
                        weight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active
                            ? WorldLensColors.obsidian
                            : WorldLensColors.stone,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CompactIconAction extends StatelessWidget {
  const _CompactIconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.highlight = false,
    this.spinning = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool highlight;
  final bool spinning;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: highlight
            ? WorldLensColors.limePulse
            : WorldLensColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: highlight
                  ? null
                  : Border.all(color: WorldLensColors.borderControl),
            ),
            alignment: Alignment.center,
            child: spinning
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: WorldLensColors.limePulse,
                    ),
                  )
                : Icon(
                    icon,
                    size: 18,
                    color: highlight
                        ? WorldLensColors.obsidian
                        : WorldLensColors.warmWhite,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ExploreLoadingCard extends StatelessWidget {
  const _ExploreLoadingCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: WorldLensColors.charcoal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: WorldLensColors.borderDefault),
        ),
        child: Column(
          children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: WorldLensColors.limePulse,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WorldLensTypography.body(
                size: 14,
                color: WorldLensColors.stone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreStateCard extends StatelessWidget {
  const _ExploreStateCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: WorldLensColors.charcoal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: WorldLensColors.borderDefault),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: WorldLensColors.graphite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WorldLensColors.borderStrong),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 22,
                color: WorldLensColors.limePulse,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WorldLensTypography.display(
                size: 19,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.stone,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onAction,
              child: Text(buttonLabel),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: onSecondary,
                child: Text(
                  secondaryLabel!,
                  style: WorldLensTypography.body(
                    size: 13,
                    weight: FontWeight.w500,
                    color: WorldLensColors.stone,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
