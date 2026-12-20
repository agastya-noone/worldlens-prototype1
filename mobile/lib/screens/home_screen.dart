import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/nearby_place.dart';
import '../models/venue_event.dart';
import '../places/geo_math.dart';
import '../places/nearby_places_controller.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/location_header_label.dart';
import '../widgets/nearby_place_card.dart';
import '../widgets/nearby_place_icon.dart';
import '../widgets/nearby_place_sheet.dart';
import '../widgets/verified_event_card.dart';

/// Location-adaptive WorldLens Home screen displaying real nearby venues,
/// a direct path into camera-first discovery, category filtering, and honest
/// status for live events & offers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCamera,
    required this.onOpenExplore,
    this.appStateOverride,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback onOpenExplore;

  /// Optional injected state for isolated widget tests.
  final WorldLensAppState? appStateOverride;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  NearbyPlaceCategory _selectedCategory = NearbyPlaceCategory.all;
  bool _initialized = false;
  WorldLensAppState? _appState;
  List<VenueEvent> _nearbyEvents = const [];
  double? _lastEventLat;
  double? _lastEventLng;
  int? _lastEventRadius;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final state = widget.appStateOverride ?? WorldLensStateScope.of(context);
      _appState = state;
      state.locationController.addListener(_maybeLoadEvents);
      state.nearbyPlacesController.addListener(_maybeLoadEvents);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        state.locationController.ensureStarted();
        state.nearbyPlacesController.ensureLoaded();
        _maybeLoadEvents();
      });
    }
  }

  Future<void> _maybeLoadEvents() async {
    final state = _appState;
    if (!mounted || state == null) return;
    final pos = state.locationController.position;
    if (pos == null) return;
    final radius = state.nearbyPlacesController.radiusMeters;
    if (_lastEventLat != null &&
        _lastEventLng != null &&
        _lastEventRadius == radius) {
      final moved = GeoMath.distanceMeters(
        _lastEventLat!,
        _lastEventLng!,
        pos.latitude,
        pos.longitude,
      );
      if (moved < 150) return;
    }

    _lastEventLat = pos.latitude;
    _lastEventLng = pos.longitude;
    _lastEventRadius = radius;

    try {
      final result = await state.eventRepository.fetchNearbyEvents(
        latitude: pos.latitude,
        longitude: pos.longitude,
        radiusMeters: radius,
      );
      if (!mounted) return;
      final now = DateTime.now();
      final visible = result.events
          .where((event) => !event.isEndedAt(now))
          .toList(growable: false);
      setState(() => _nearbyEvents = visible);
    } catch (_) {
      // Keep existing events silently if provider lookup fails.
    }
  }

  @override
  void dispose() {
    _appState?.locationController.removeListener(_maybeLoadEvents);
    _appState?.nearbyPlacesController.removeListener(_maybeLoadEvents);
    _searchController.dispose();
    super.dispose();
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<NearbyPlace> _filterPlaces(List<NearbyPlace> source) {
    final q = _searchQuery.trim().toLowerCase();
    return source.where((place) {
      final matchesCat = _selectedCategory == NearbyPlaceCategory.all ||
          place.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          place.name.toLowerCase().contains(q) ||
          place.rawCategoryLabel.toLowerCase().contains(q) ||
          (place.address?.toLowerCase().contains(q) ?? false) ||
          (place.cuisine?.toLowerCase().contains(q) ?? false);
      return matchesCat && matchesQuery;
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = NearbyPlaceCategory.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appStateOverride ?? WorldLensStateScope.of(context);
    final location = appState.locationController;
    final placesCtrl = appState.nearbyPlacesController;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 112;

    return ColoredBox(
      color: WorldLensColors.obsidian,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          appState,
          placesCtrl,
        ]),
        builder: (context, _) {
          final filtered = _filterPlaces(placesCtrl.allPlaces);
          final topPlaces = filtered.take(12).toList();
          final saved = appState.savedVenues;

          return RefreshIndicator(
            color: WorldLensColors.limePulse,
            backgroundColor: WorldLensColors.charcoal,
            onRefresh: placesCtrl.refresh,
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
                          // Top brand lockup + Open Lens shortcut
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const BrandMark(size: 26),
                                  const SizedBox(width: 10),
                                  Text(
                                    'WorldLens',
                                    style: WorldLensTypography.display(
                                      size: 17,
                                      weight: FontWeight.w600,
                                      letterSpacing: -0.02,
                                    ),
                                  ),
                                ],
                              ),
                              Material(
                                color: WorldLensColors.surfaceSecondaryButton,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: widget.onOpenCamera,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: WorldLensColors.borderControl,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          LucideIcons.scan,
                                          size: 14,
                                          color: WorldLensColors.limePulse,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Open Lens',
                                          style: WorldLensTypography.body(
                                            size: 12,
                                            weight: FontWeight.w500,
                                            color: WorldLensColors.warmWhite,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Real GPS Locality / City or Resolved Venue
                          LocationHeaderLabel(
                            locationController: location,
                            currentVenueResolver: appState.currentVenueResolver,
                            onTapActive: widget.onOpenExplore,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _timeGreeting(),
                            style: WorldLensTypography.display(
                              size: 28,
                              weight: FontWeight.w600,
                              height: 1.1,
                              letterSpacing: -0.025,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Direct WorldLens Camera Discovery Card
                          _CameraDiscoveryCard(
                            placesCtrl: placesCtrl,
                            onOpenCamera: widget.onOpenCamera,
                          ),
                          const SizedBox(height: 18),

                          // Search Field for real nearby venues
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: WorldLensTypography.body(
                              size: 14,
                              color: WorldLensColors.warmWhite,
                            ),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Search nearby cafes, shops, parks...',
                              prefixIcon: const Icon(
                                LucideIcons.search,
                                size: 18,
                                color: WorldLensColors.muted,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      tooltip: 'Clear search',
                                      icon: const Icon(
                                        LucideIcons.x,
                                        size: 16,
                                        color: WorldLensColors.stone,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // Supported Venue Category Chips
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      physics: const BouncingScrollPhysics(),
                      itemCount: NearbyPlaceCategory.values.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = NearbyPlaceCategory.values[index];
                        final active = _selectedCategory == cat;
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? WorldLensColors.limePulse
                                    : WorldLensColors.surfaceInput,
                                borderRadius: BorderRadius.circular(12),
                                border: active
                                    ? null
                                    : Border.all(
                                        color: WorldLensColors.borderDefault,
                                      ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    iconForPlaceCategory(cat),
                                    size: 14,
                                    color: active
                                        ? WorldLensColors.obsidian
                                        : WorldLensColors.stone,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    cat.label,
                                    style: WorldLensTypography.body(
                                      size: 13,
                                      weight: active
                                          ? FontWeight.w600
                                          : FontWeight.w500,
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
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),

                // Verified Nearby Events (active & upcoming only; ended excluded)
                if (_nearbyEvents.isNotEmpty &&
                    _searchQuery.isEmpty &&
                    _selectedCategory == NearbyPlaceCategory.all) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _SectionHeader(
                        title: 'Verified events',
                        meta: '${_nearbyEvents.length} nearby',
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 14)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          for (final event in _nearbyEvents) ...[
                            VerifiedEventCard(
                              event: event,
                              onTap: () {
                                final venue =
                                    appState.venueCatalog.findById(event.venueId);
                                final pos = location.position;
                                if (venue != null && pos != null) {
                                  showNearbyPlaceDetailSheet(
                                    context,
                                    venue.toNearbyPlace(
                                      userLatitude: pos.latitude,
                                      userLongitude: pos.longitude,
                                    ),
                                    appState: appState,
                                  );
                                }
                              },
                              onOpenSource: event.sourceUrl != null
                                  ? () => appState.actionLauncher
                                      .openWebsite(event.sourceUrl!)
                                  : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],

                // Saved Venues Quick Section (if any saved locally)
                if (saved.isNotEmpty &&
                    _searchQuery.isEmpty &&
                    _selectedCategory == NearbyPlaceCategory.all) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _SectionHeader(
                        title: 'Saved venues',
                        meta: '${saved.length} saved',
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 14)),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: saved.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final place = saved[index];
                          return _CompactSavedVenueChip(
                            place: place,
                            onTap: () =>
                                showNearbyPlaceDetailSheet(context, place),
                          );
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],

                // Real Nearby Venues Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            'Nearby venues',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WorldLensTypography.display(
                              size: 20,
                              weight: FontWeight.w600,
                              letterSpacing: -0.02,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: widget.onOpenExplore,
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore all',
                                maxLines: 1,
                                style: WorldLensTypography.body(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: WorldLensColors.limePulse,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                LucideIcons.arrowUpRight,
                                size: 14,
                                color: WorldLensColors.limePulse,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // Nearby Venues State Machine
                ..._buildNearbyVenuesSlivers(
                  context,
                  appState: appState,
                  location: location,
                  placesCtrl: placesCtrl,
                  filtered: topPlaces,
                ),

                // Honest Events & Offers Provider Status Card
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: WorldLensColors.charcoal,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: WorldLensColors.borderDefault),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: WorldLensColors.graphite,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: WorldLensColors.borderStrong,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              LucideIcons.sparkles,
                              size: 18,
                              color: WorldLensColors.limePulse,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live events & offers',
                                  style: WorldLensTypography.display(
                                    size: 15,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'No verified local event or offer feed is connected yet. Venue gatherings and offers will appear here once connected to the backend.',
                                  style: WorldLensTypography.body(
                                    size: 12,
                                    color: WorldLensColors.stone,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // OpenStreetMap Attribution Footer
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, bottomPadding),
                    child: Text(
                      placesCtrl.attribution,
                      style: WorldLensTypography.body(
                        size: 11,
                        color: WorldLensColors.muted,
                      ),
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

  List<Widget> _buildNearbyVenuesSlivers(
    BuildContext context, {
    required WorldLensAppState appState,
    required LocationSessionController location,
    required NearbyPlacesController placesCtrl,
    required List<NearbyPlace> filtered,
  }) {
    if (location.position == null) {
      return [
        SliverToBoxAdapter(
          child: ListenableBuilder(
            listenable: location,
            builder: (context, _) {
              final status = location.status;
              if (status == LocationStatus.permissionDenied ||
                  status == LocationStatus.permissionPermanentlyDenied ||
                  status == LocationStatus.serviceDisabled ||
                  status == LocationStatus.unavailable ||
                  status == LocationStatus.error) {
                return _HomeStatusCard(
                  icon: LucideIcons.mapPinOff,
                  title: status == LocationStatus.serviceDisabled
                      ? 'Location is turned off'
                      : 'Location needed for nearby places',
                  message:
                      'Enable location access to see real cafes, shops, and venues around you.',
                  actionLabel:
                      status == LocationStatus.permissionPermanentlyDenied
                          ? 'Open Settings'
                          : status == LocationStatus.serviceDisabled
                              ? 'Turn On Location'
                              : 'Retry Location',
                  onAction: () {
                    if (status == LocationStatus.permissionPermanentlyDenied) {
                      location.openAppSettings();
                    } else if (status == LocationStatus.serviceDisabled) {
                      location.openLocationSettings();
                    } else {
                      location.start(force: true);
                    }
                  },
                );
              }

              return const _HomeLoadingCard(
                message: 'Finding your location...',
              );
            },
          ),
        ),
      ];
    }

    switch (placesCtrl.status) {
      case NearbyPlacesStatus.idle:
      case NearbyPlacesStatus.waitingForLocation:
      case NearbyPlacesStatus.loading:
        return [
          SliverToBoxAdapter(
            child: _HomeLoadingCard(
              message:
                  'Discovering places within ${GeoMath.formatRadius(placesCtrl.radiusMeters)}...',
            ),
          ),
        ];

      case NearbyPlacesStatus.error:
        return [
          SliverToBoxAdapter(
            child: _HomeStatusCard(
              icon: LucideIcons.wifiOff,
              title: 'Could not load nearby venues',
              message: placesCtrl.errorMessage ??
                  'Check your internet connection and tap Retry.',
              actionLabel: 'Retry',
              onAction: placesCtrl.refresh,
            ),
          ),
        ];

      case NearbyPlacesStatus.empty:
        return [
          SliverToBoxAdapter(
            child: _HomeStatusCard(
              icon: LucideIcons.compass,
              title: 'No nearby venues found',
              message:
                  'OpenStreetMap returned no listed venues within ${GeoMath.formatRadius(placesCtrl.radiusMeters)}.',
              actionLabel: 'Expand to 2 km',
              onAction: () => placesCtrl.setRadius(2000),
            ),
          ),
        ];

      case NearbyPlacesStatus.loaded:
        if (filtered.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: _HomeStatusCard(
                icon: LucideIcons.search,
                title: 'No matching nearby venues',
                message:
                    'Try another category or clear your search to see everything nearby.',
                actionLabel: 'Reset Filters',
                onAction: _resetFilters,
              ),
            ),
          ];
        }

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
                  isSaved: appState.isVenueSaved(place.id),
                  onToggleSave: () => appState.toggleSaveVenue(place),
                  onTap: () => showNearbyPlaceDetailSheet(context, place),
                );
              },
            ),
          ),
        ];
    }
  }
}

class _CameraDiscoveryCard extends StatelessWidget {
  const _CameraDiscoveryCard({
    required this.placesCtrl,
    required this.onOpenCamera,
  });

  final NearbyPlacesController placesCtrl;
  final VoidCallback onOpenCamera;

  @override
  Widget build(BuildContext context) {
    final shownCount = placesCtrl.filteredPlaces.length;
    final hasOnlyVerified = shownCount > 0 &&
        placesCtrl.filteredPlaces.every((p) => p.isVerified);
    final radiusText = GeoMath.formatRadius(placesCtrl.radiusMeters);
    final countText = placesCtrl.status == NearbyPlacesStatus.loaded
        ? (hasOnlyVerified
            ? 'Showing $shownCount verified venue${shownCount == 1 ? '' : 's'} within $radiusText'
            : 'Showing $shownCount result${shownCount == 1 ? '' : 's'} within $radiusText')
        : 'Live camera + compass bearing discovery';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1E15),
            WorldLensColors.charcoal,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: WorldLensColors.limePulse.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            countText,
            style: WorldLensTypography.mono(
              size: 11,
              weight: FontWeight.w500,
              color: WorldLensColors.limePulse,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Point your camera. Discover nearby places.',
            style: WorldLensTypography.display(
              size: 20,
              weight: FontWeight.w600,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'See real cafes, restaurants, shops, and landmarks around your direction using GPS and compass bearing.',
            style: WorldLensTypography.body(
              size: 13,
              color: WorldLensColors.stone,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onOpenCamera,
            icon: const Icon(LucideIcons.scan, size: 17),
            label: const Text('Open WorldLens Camera'),
          ),
        ],
      ),
    );
  }
}

class _CompactSavedVenueChip extends StatelessWidget {
  const _CompactSavedVenueChip({
    required this.place,
    required this.onTap,
  });

  final NearbyPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 196,
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      iconForPlaceCategory(place.category),
                      size: 14,
                      color: WorldLensColors.limePulse,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        place.rawCategoryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WorldLensTypography.mono(
                          size: 10,
                          color: WorldLensColors.stone,
                        ),
                      ),
                    ),
                    Text(
                      GeoMath.formatDistance(place.distanceMeters),
                      style: WorldLensTypography.mono(
                        size: 11,
                        color: WorldLensColors.limePulse,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  place.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.display(
                    size: 14,
                    weight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.meta,
  });

  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: WorldLensColors.borderStrong),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: WorldLensTypography.display(
              size: 18,
              weight: FontWeight.w600,
            ),
          ),
          Text(
            meta,
            style: WorldLensTypography.mono(
              size: 12,
              color: WorldLensColors.limePulse,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLoadingCard extends StatelessWidget {
  const _HomeLoadingCard({required this.message});

  final String message;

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
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: WorldLensColors.limePulse,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.stone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeStatusCard extends StatelessWidget {
  const _HomeStatusCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: WorldLensColors.charcoal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: WorldLensColors.borderDefault),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: WorldLensColors.limePulse),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WorldLensTypography.display(
                size: 17,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.stone,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
