import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../backend/serverpod_gateway.dart';
import '../backend/worldlens_backend_service.dart';
import '../data/app_state.dart';
import '../models/nearby_place.dart';
import '../models/online_reviews.dart';
import '../models/venue_event.dart';
import '../models/venue_offer.dart';
import '../places/geo_math.dart';
import '../places/venue_action_launcher.dart';
import '../places/venue_intelligence_repository.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import '../widgets/community_reviews_section.dart';
import '../widgets/nearby_place_icon.dart';
import '../widgets/online_google_reviews_section.dart';
import '../widgets/verified_event_card.dart';

/// Dedicated full-screen venue details experience displaying verified provider
/// data, saved-venue bookmarking, external navigation, and honest events/offers
/// sections.
class VenueDetailsScreen extends StatefulWidget {
  const VenueDetailsScreen({
    super.key,
    required this.place,
    this.appState,
    this.intelligenceRepository,
    this.actionLauncher,
    this.backendService,
    this.onlineReviewsLoader,
  });

  final NearbyPlace place;
  final WorldLensAppState? appState;
  final VenueIntelligenceRepository? intelligenceRepository;
  final VenueActionLauncher? actionLauncher;
  final WorldLensBackendService? backendService;
  final OnlineReviewsLoader? onlineReviewsLoader;

  @override
  State<VenueDetailsScreen> createState() => _VenueDetailsScreenState();
}

class _VenueDetailsScreenState extends State<VenueDetailsScreen> {
  VenueIntelligenceSnapshot? _intelligence;
  bool _loadingIntelligence = true;
  bool _syncingLiveEvents = false;
  String? _liveSyncMessage;
  bool _localSavedFallback = false;
  bool _copiedNotice = false;
  WorldLensBackendService? _ownedBackendService;

  WorldLensBackendService _resolveBackendService(WorldLensAppState? state) {
    return widget.backendService ??
        state?.backendService ??
        (_ownedBackendService ??= WorldLensBackendService());
  }

  @override
  void dispose() {
    _ownedBackendService?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadIntelligence();
  }

  Future<void> _loadIntelligence() async {
    final repo =
        widget.intelligenceRepository ??
        widget.appState?.venueIntelligenceRepository ??
        const UnconnectedVenueIntelligenceRepository();
    try {
      final result = await repo.fetchForVenue(widget.place.id);
      if (!mounted) return;
      setState(() {
        _intelligence = result;
        _loadingIntelligence = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _intelligence = const VenueIntelligenceSnapshot();
        _loadingIntelligence = false;
      });
    }
  }

  WorldLensAppState? _resolveState(BuildContext context) {
    return widget.appState ?? WorldLensStateScope.maybeOf(context);
  }

  VenueActionLauncher _resolveLauncher(BuildContext context) {
    return widget.actionLauncher ??
        _resolveState(context)?.actionLauncher ??
        const UrlLauncherVenueActionLauncher();
  }

  Future<void> _handleRefreshLiveEvents(WorldLensAppState? state) async {
    if (_syncingLiveEvents) return;
    setState(() {
      _syncingLiveEvents = true;
      _liveSyncMessage = null;
    });

    final backend = _resolveBackendService(state);
    final outcome = await backend.syncVenueEventsWithTimeout(
      widget.place.id,
      timeout: const Duration(seconds: 6),
    );
    if (!mounted) return;

    await _loadIntelligence();
    if (!mounted) return;

    setState(() {
      _syncingLiveEvents = false;
      _liveSyncMessage =
          outcome.message ??
          (outcome.succeeded
              ? (outcome.eventsAdded > 0 || outcome.eventsUpdated > 0
                    ? 'Synced ${outcome.eventsAdded} new, ${outcome.eventsUpdated} updated.'
                    : 'Events are already up to date.')
              : 'Showing local verified events.');
    });
  }

  Future<void> _handleBookmark(BuildContext context) async {
    final state = _resolveState(context);
    if (state != null) {
      await state.toggleSaveVenue(widget.place);
    } else {
      setState(() => _localSavedFallback = !_localSavedFallback);
    }
  }

  Future<void> _handleCopySummary() async {
    final p = widget.place;
    final text = StringBuffer('${p.name} (${p.rawCategoryLabel})');
    if (p.address != null) {
      text.write(' — ${p.address}');
    }
    text.write(
      ' · ${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
    );
    await Clipboard.setData(ClipboardData(text: text.toString()));
    if (!mounted) return;
    setState(() => _copiedNotice = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copiedNotice = false);
      }
    });
  }

  Future<void> _handleNavigate(BuildContext context) async {
    final launcher = _resolveLauncher(context);
    final launched = await launcher.openNavigation(widget.place);
    if (!launched && context.mounted) {
      await Clipboard.setData(
        ClipboardData(
          text:
              '${widget.place.latitude.toStringAsFixed(6)}, ${widget.place.longitude.toStringAsFixed(6)}',
        ),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No maps app found — coordinates copied to clipboard.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _resolveState(context);
    final launcher = _resolveLauncher(context);
    final place = widget.place;
    final bearing = place.bearingDegrees.round() % 360;
    final cardinal = GeoMath.cardinalFromBearing(place.bearingDegrees);

    return Scaffold(
      backgroundColor: WorldLensColors.obsidian,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Compact Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  _CircleBarButton(
                    icon: LucideIcons.arrowLeft,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Venue details',
                      textAlign: TextAlign.center,
                      style: WorldLensTypography.display(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CircleBarButton(
                    icon: _copiedNotice
                        ? LucideIcons.check
                        : LucideIcons.share2,
                    tooltip: 'Copy venue details',
                    iconColor: _copiedNotice
                        ? WorldLensColors.limePulse
                        : WorldLensColors.warmWhite,
                    onTap: _handleCopySummary,
                  ),
                  const SizedBox(width: 8),
                  state == null
                      ? _CircleBarButton(
                          icon: LucideIcons.bookmark,
                          tooltip: _localSavedFallback
                              ? 'Remove saved venue'
                              : 'Save venue',
                          iconColor: _localSavedFallback
                              ? WorldLensColors.limePulse
                              : WorldLensColors.warmWhite,
                          fillIcon: _localSavedFallback,
                          onTap: () => _handleBookmark(context),
                        )
                      : ListenableBuilder(
                          listenable: state,
                          builder: (context, _) {
                            final saved = state.isVenueSaved(place.id);
                            return _CircleBarButton(
                              icon: LucideIcons.bookmark,
                              tooltip: saved
                                  ? 'Remove saved venue'
                                  : 'Save venue',
                              iconColor: saved
                                  ? WorldLensColors.limePulse
                                  : WorldLensColors.warmWhite,
                              fillIcon: saved,
                              onTap: () => _handleBookmark(context),
                            );
                          },
                        ),
                ],
              ),
            ),

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Summary Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: WorldLensColors.charcoal,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: WorldLensColors.borderDefault,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: WorldLensColors.graphite,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: WorldLensColors.borderStrong,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  iconForPlaceCategory(place.category),
                                  size: 24,
                                  color: WorldLensColors.limePulse,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            place.rawCategoryLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: WorldLensTypography.mono(
                                              size: 11,
                                              weight: FontWeight.w500,
                                              color: WorldLensColors.limePulse,
                                            ),
                                          ),
                                        ),
                                        if (place.isVerified) ...[
                                          const SizedBox(width: 8),
                                          const Icon(
                                            LucideIcons.badgeCheck,
                                            size: 13,
                                            color: WorldLensColors.limePulse,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            'Verified',
                                            style: WorldLensTypography.body(
                                              size: 10,
                                              weight: FontWeight.w600,
                                              color: WorldLensColors.warmWhite,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      place.name,
                                      style: WorldLensTypography.display(
                                        size: 24,
                                        weight: FontWeight.w600,
                                        height: 1.15,
                                        letterSpacing: -0.02,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: WorldLensColors.obsidian,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: WorldLensColors.borderDefault,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MetricTile(
                                    label: 'Distance',
                                    value: GeoMath.formatDistance(
                                      place.distanceMeters,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: WorldLensColors.borderDefault,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _MetricTile(
                                    label: 'Direction',
                                    value: '$bearing° $cardinal',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Description (only when provided)
                    if (place.description != null) ...[
                      Text(
                        'About',
                        style: WorldLensTypography.display(
                          size: 18,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        place.description!,
                        style: WorldLensTypography.body(
                          size: 14,
                          color: WorldLensColors.bodyText,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Verified Details Card
                    Text(
                      'Place details',
                      style: WorldLensTypography.display(
                        size: 18,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: WorldLensColors.charcoal,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: WorldLensColors.borderDefault,
                        ),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: LucideIcons.mapPin,
                            label: 'Address',
                            value: place.address,
                            fallback: 'Address not available in OpenStreetMap',
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: LucideIcons.clock,
                            label: 'Opening hours',
                            value: place.openingHours,
                            fallback:
                                'Opening hours not available in OpenStreetMap',
                          ),
                          if (place.cuisine != null) ...[
                            const SizedBox(height: 14),
                            _InfoRow(
                              icon: LucideIcons.utensils,
                              label: 'Cuisine',
                              value: place.cuisine,
                              fallback: 'Not provided',
                            ),
                          ],
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: LucideIcons.globe,
                            label: 'Website',
                            value: place.website,
                            fallback: 'Website not provided in OpenStreetMap',
                            onTap: place.website == null
                                ? null
                                : () => launcher.openWebsite(place.website!),
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: LucideIcons.phone,
                            label: 'Phone',
                            value: place.phone,
                            fallback: 'Phone not provided in OpenStreetMap',
                            onTap: place.phone == null
                                ? null
                                : () => launcher.callPhone(place.phone!),
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: LucideIcons.navigation,
                            label: 'Geographic location',
                            value:
                                '${place.latitude.toStringAsFixed(5)}, ${place.longitude.toStringAsFixed(5)}',
                            fallback: 'Unavailable',
                            isMono: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Events & Offers Intelligence Section (strictly non-fabricated)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Events & offers',
                            style: WorldLensTypography.display(
                              size: 18,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _syncingLiveEvents
                              ? null
                              : () => _handleRefreshLiveEvents(state),
                          style: TextButton.styleFrom(
                            foregroundColor: WorldLensColors.limePulse,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: _syncingLiveEvents
                              ? const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: WorldLensColors.limePulse,
                                  ),
                                )
                              : const Icon(LucideIcons.refreshCw, size: 13),
                          label: Text(
                            _syncingLiveEvents
                                ? 'Syncing…'
                                : 'Refresh Live Events',
                            style: WorldLensTypography.body(
                              size: 11,
                              weight: FontWeight.w600,
                              color: WorldLensColors.limePulse,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_liveSyncMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _liveSyncMessage!,
                        style: WorldLensTypography.body(
                          size: 11,
                          color: WorldLensColors.stone,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _IntelligenceSection(
                      loading: _loadingIntelligence,
                      snapshot: _intelligence,
                      onOpenEventSource: (url) => launcher.openWebsite(url),
                    ),
                    const SizedBox(height: 24),

                    // Online Reviews — Google (on-demand Place Details, separate from WorldLens DB)
                    OnlineGoogleReviewsSection(
                      placeIdOrVenueKey: place.provider == 'google_places'
                          ? (place.providerPlaceId ?? place.id)
                          : place.id,
                      loader: widget.onlineReviewsLoader ??
                          (state?.backendService.gateway is ServerpodGateway
                              ? (state!.backendService.gateway
                                      as ServerpodGateway)
                                  .getOnlineReviews
                              : null),
                      actionLauncher: launcher,
                      fallbackGoogleMapsUri: place.googleMapsUri,
                    ),
                    const SizedBox(height: 24),

                    // WorldLens Community Reviews (PostgreSQL-backed, kept separate)
                    CommunityReviewsSection(
                      venueKey: place.id,
                      backendService: _resolveBackendService(state),
                      initialAggregate: _intelligence?.reviewAggregate,
                    ),
                    const SizedBox(height: 18),

                    Text(
                      'Source: ${place.sourceAttribution} · Verified provider fields only.',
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

            // Sticky Bottom Action Bar
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                (MediaQuery.paddingOf(context).bottom > 12
                    ? MediaQuery.paddingOf(context).bottom
                    : 12),
              ),
              decoration: const BoxDecoration(
                color: WorldLensColors.obsidian,
                border: Border(
                  top: BorderSide(color: WorldLensColors.borderSubtle),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () => _handleNavigate(context),
                      icon: const Icon(LucideIcons.navigation, size: 16),
                      label: const Text('Navigate'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Material(
                      color: WorldLensColors.surfaceSecondaryButton,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: WorldLensColors.borderControl,
                            ),
                          ),
                          child: Text(
                            'Close',
                            style: WorldLensTypography.body(
                              size: 14,
                              weight: FontWeight.w500,
                              color: WorldLensColors.warmWhite,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntelligenceSection extends StatelessWidget {
  const _IntelligenceSection({
    required this.loading,
    required this.snapshot,
    this.onOpenEventSource,
  });

  final bool loading;
  final VenueIntelligenceSnapshot? snapshot;
  final ValueChanged<String>? onOpenEventSource;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: WorldLensColors.charcoal,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: WorldLensColors.borderDefault),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: WorldLensColors.limePulse,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Checking venue events & offers...',
              style: WorldLensTypography.body(
                size: 13,
                color: WorldLensColors.stone,
              ),
            ),
          ],
        ),
      );
    }

    final events = snapshot?.events ?? const <VenueEvent>[];
    final offers = snapshot?.offers ?? const <VenueOffer>[];

    if (events.isEmpty && offers.isEmpty) {
      return Container(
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
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: WorldLensColors.surfaceInput,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: WorldLensColors.borderDefault),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.calendar,
                size: 16,
                color: WorldLensColors.muted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No verified events or offers yet',
                    style: WorldLensTypography.body(
                      size: 13,
                      weight: FontWeight.w600,
                      color: WorldLensColors.warmWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Live gatherings and venue offers will appear here once a verified event provider or backend is connected.',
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
      );
    }

    return Column(
      children: [
        for (final event in events) ...[
          VerifiedEventCard(
            event: event,
            onOpenSource: event.sourceUrl != null && onOpenEventSource != null
                ? () => onOpenEventSource!(event.sourceUrl!)
                : null,
          ),
          const SizedBox(height: 10),
        ],
        for (final offer in offers) ...[
          _VenueOfferTile(offer: offer),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _VenueOfferTile extends StatelessWidget {
  const _VenueOfferTile({required this.offer});

  final VenueOffer offer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: WorldLensColors.limePulse.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offer.isSampleData
                ? 'SAMPLE OFFER · ${offer.dataSource}'
                : 'OFFER · ${offer.dataSource}',
            style: WorldLensTypography.mono(
              size: 10,
              color: WorldLensColors.limePulse,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            offer.title,
            style: WorldLensTypography.display(
              size: 15,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            offer.description,
            style: WorldLensTypography.body(
              size: 12,
              color: WorldLensColors.stone,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBarButton extends StatelessWidget {
  const _CircleBarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = WorldLensColors.warmWhite,
    this.fillIcon = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;
  final bool fillIcon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: WorldLensColors.surfaceInput,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: WorldLensColors.borderControl),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18,
              color: iconColor,
              fill: fillIcon ? 1.0 : 0.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: WorldLensTypography.body(
            size: 11,
            color: WorldLensColors.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: WorldLensTypography.mono(
            size: 15,
            weight: FontWeight.w500,
            color: WorldLensColors.warmWhite,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.fallback,
    this.isMono = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String fallback;
  final bool isMono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.trim().isNotEmpty;
    final displayText = hasValue ? value! : fallback;

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: WorldLensColors.surfaceInput,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: WorldLensColors.borderDefault),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: hasValue ? WorldLensColors.limePulse : WorldLensColors.muted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: WorldLensTypography.body(
                  size: 11,
                  color: WorldLensColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayText,
                style: isMono
                    ? WorldLensTypography.mono(
                        size: 13,
                        color: hasValue
                            ? WorldLensColors.warmWhite
                            : WorldLensColors.muted,
                      )
                    : WorldLensTypography.body(
                        size: 13,
                        color: hasValue && onTap != null
                            ? WorldLensColors.limePulse
                            : (hasValue
                                  ? WorldLensColors.softText
                                  : WorldLensColors.muted),
                      ),
              ),
            ],
          ),
        ),
        if (onTap != null && hasValue)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(
              LucideIcons.externalLink,
              size: 14,
              color: WorldLensColors.stone,
            ),
          ),
      ],
    );

    if (onTap == null || !hasValue) return content;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }
}
