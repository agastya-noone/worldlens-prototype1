import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../camera/venue_signage_recognizer.dart';
import '../models/venue_event.dart';
import '../places/geo_math.dart';
import '../places/venue_action_launcher.dart';
import '../places/venue_intelligence_repository.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import 'nearby_place_icon.dart';
import 'verified_event_card.dart';
import 'external_reviews_section.dart';

/// Polished floating card shown over the live camera preview when a building
/// or campus signboard has been **visually recognized via on-device OCR**.
///
/// Displays strictly the visually matched venue's details and verified
/// intelligence — never falling back to or blending with the GPS/geofence venue.
class CameraRecognizedVenueCard extends StatefulWidget {
  const CameraRecognizedVenueCard({
    super.key,
    required this.result,
    required this.intelligenceRepository,
    required this.onViewDetails,
    required this.onClear,
    required this.onRescan,
    this.isScanning = false,
    this.actionLauncher,
  });

  final SignageRecognitionResult result;
  final VenueIntelligenceRepository intelligenceRepository;
  final VoidCallback onViewDetails;
  final VoidCallback onClear;
  final VoidCallback onRescan;
  final bool isScanning;
  final VenueActionLauncher? actionLauncher;

  @override
  State<CameraRecognizedVenueCard> createState() =>
      _CameraRecognizedVenueCardState();
}

class _CameraRecognizedVenueCardState extends State<CameraRecognizedVenueCard> {
  String? _loadedVenueId;
  VenueIntelligenceSnapshot? _snapshot;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadIntelligence(initial: true);
  }

  @override
  void didUpdateWidget(covariant CameraRecognizedVenueCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result.venue.id != widget.result.venue.id) {
      _loadIntelligence();
    }
  }

  Future<void> _loadIntelligence({bool initial = false}) async {
    final venueId = widget.result.venue.id;
    _loadedVenueId = venueId;
    if (initial) {
      _loading = true;
      _snapshot = null;
    } else {
      setState(() {
        _loading = true;
        _snapshot = null;
      });
    }

    try {
      final result = await widget.intelligenceRepository.fetchForVenue(venueId);
      if (!mounted || _loadedVenueId != venueId) return;
      setState(() {
        _snapshot = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || _loadedVenueId != venueId) return;
      setState(() {
        _snapshot = const VenueIntelligenceSnapshot();
        _loading = false;
      });
    }
  }

  String _buildSummaryLine(int eventCount, int offersCount) {
    final eventsText = eventCount == 0
        ? 'No upcoming events yet'
        : '$eventCount upcoming/active event${eventCount == 1 ? '' : 's'}';
    final offersText = offersCount == 0
        ? 'No verified offers yet'
        : '$offersCount offer${offersCount == 1 ? '' : 's'}';
    final aggregate = _snapshot?.reviewAggregate;
    final reviewsText = aggregate == null
        ? 'Community reviews not connected yet'
        : (aggregate.reviewCount == 0 || aggregate.averageRating == null
              ? 'No community reviews yet'
              : '${aggregate.averageRating!.toStringAsFixed(1)}/5 (${aggregate.reviewCount} community review${aggregate.reviewCount == 1 ? '' : 's'})');
    return '$eventsText · $offersText · $reviewsText';
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.result.venue;
    final distance = widget.result.distanceMeters;
    final now = DateTime.now();
    final visibleEvents = (_snapshot?.events ?? const <VenueEvent>[])
        .where((e) => !e.isEndedAt(now))
        .toList(growable: false);
    final offersCount = _snapshot?.offers.length ?? 0;
    final confidencePct = (widget.result.confidence * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: WorldLensColors.charcoal.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: WorldLensColors.limePulse.withValues(alpha: 0.55),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top badge row: RECOGNIZED VIA CAMERA + Clear button
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: WorldLensColors.limeDim,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: WorldLensColors.limePulse.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.scanText,
                                size: 12,
                                color: WorldLensColors.limePulse,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'RECOGNIZED VIA CAMERA',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: WorldLensTypography.mono(
                                    size: 10,
                                    weight: FontWeight.w600,
                                    color: WorldLensColors.limePulse,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: widget.isScanning ? null : widget.onClear,
                        style: TextButton.styleFrom(
                          foregroundColor: WorldLensColors.stone,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(LucideIcons.x, size: 14),
                        label: Text(
                          'Clear',
                          style: WorldLensTypography.body(
                            size: 12,
                            weight: FontWeight.w500,
                            color: WorldLensColors.stone,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Canonical venue identity
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: WorldLensColors.graphite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: WorldLensColors.borderStrong,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          iconForPlaceCategory(venue.category),
                          size: 20,
                          color: WorldLensColors.limePulse,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              venue.officialName,
                              style: WorldLensTypography.display(
                                size: 18,
                                weight: FontWeight.w600,
                                height: 1.18,
                                letterSpacing: -0.02,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  venue.rawCategoryLabel,
                                  style: WorldLensTypography.mono(
                                    size: 11,
                                    color: WorldLensColors.softText,
                                  ),
                                ),
                                if (distance != null && distance.isFinite)
                                  Text(
                                    '· ${GeoMath.formatDistance(distance)} away',
                                    style: WorldLensTypography.mono(
                                      size: 11,
                                      color: WorldLensColors.stone,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // OCR match evidence chip (honest confidence + matched alias)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: WorldLensColors.obsidian.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: WorldLensColors.borderDefault),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.badgeCheck,
                          size: 13,
                          color: WorldLensColors.limePulse,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Matched “${widget.result.matchedAlias}” · $confidencePct% text confidence',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WorldLensTypography.mono(
                              size: 10,
                              color: WorldLensColors.stone,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (venue.address != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            LucideIcons.mapPin,
                            size: 13,
                            color: WorldLensColors.muted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            venue.address!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.softText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 10),

                  // Venue-specific events / honest empty states
                  if (_loading)
                    Row(
                      children: [
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: WorldLensColors.limePulse,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Loading verified venue info…',
                            style: WorldLensTypography.body(
                              size: 11,
                              color: WorldLensColors.stone,
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    ExternalReviewsSection(snapshot: _snapshot, compact: true),
                    if (visibleEvents.isNotEmpty) ...[
                      _UpcomingCameraEventBox(
                        event: visibleEvents.first,
                        now: now,
                        onOpenSource: visibleEvents.first.sourceUrl != null
                            ? () {
                                final launcher =
                                    widget.actionLauncher ??
                                    const UrlLauncherVenueActionLauncher();
                                launcher.openWebsite(
                                  visibleEvents.first.sourceUrl!,
                                );
                              }
                            : null,
                      ),
                      if (visibleEvents.length > 1) ...[
                        const SizedBox(height: 6),
                        _SecondaryCameraEventRow(
                          event: visibleEvents[1],
                          now: now,
                        ),
                      ],
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: widget.onViewDetails,
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View All Events (${visibleEvents.length})',
                                style: WorldLensTypography.mono(
                                  size: 11,
                                  weight: FontWeight.w600,
                                  color: WorldLensColors.limePulse,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                LucideIcons.chevronRight,
                                size: 13,
                                color: WorldLensColors.limePulse,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      _buildSummaryLine(visibleEvents.length, offersCount),
                      style: WorldLensTypography.body(
                        size: 11,
                        color: WorldLensColors.muted,
                        height: 1.35,
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Actions: View Details + Rescan (overflow-safe on narrow widths)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final viewDetailsButton = ElevatedButton.icon(
                        onPressed: widget.onViewDetails,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: WorldLensColors.limePulse,
                          foregroundColor: WorldLensColors.obsidian,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.arrowUpRight, size: 16),
                        label: const Text(
                          'View Details',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );

                      final rescanButton = OutlinedButton.icon(
                        onPressed: widget.isScanning ? null : widget.onRescan,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: WorldLensColors.warmWhite,
                          disabledForegroundColor: WorldLensColors.muted,
                          side: const BorderSide(
                            color: WorldLensColors.borderControl,
                          ),
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.refreshCw, size: 14),
                        label: const Text(
                          'Rescan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );

                      if (constraints.maxWidth < 260) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            viewDetailsButton,
                            const SizedBox(height: 8),
                            rescanButton,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(flex: 3, child: viewDetailsButton),
                          const SizedBox(width: 10),
                          Expanded(flex: 2, child: rescanButton),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingCameraEventBox extends StatelessWidget {
  const _UpcomingCameraEventBox({
    required this.event,
    required this.now,
    this.onOpenSource,
  });

  final VenueEvent event;
  final DateTime now;
  final VoidCallback? onOpenSource;

  String? _domainLabel(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.host.isEmpty) return null;
    final host = uri.host.toLowerCase();
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  @override
  Widget build(BuildContext context) {
    final dateText = VerifiedEventCard.formatDateRange(
      event.startTime,
      event.endTime,
    );
    final statusLabel = event.statusAt(now).label;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: WorldLensColors.graphite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: WorldLensColors.limePulse.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.calendar,
                size: 13,
                color: WorldLensColors.limePulse,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.display(
                    size: 13,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                statusLabel,
                style: WorldLensTypography.mono(
                  size: 10,
                  color: WorldLensColors.limePulse,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Wrap(
            spacing: 6,
            runSpacing: 3,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                dateText,
                style: WorldLensTypography.mono(
                  size: 10,
                  color: WorldLensColors.stone,
                ),
              ),
              Text(
                '· ${event.category}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WorldLensTypography.mono(
                  size: 10,
                  color: WorldLensColors.muted,
                ),
              ),
              if (event.isDemoPreview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: WorldLensColors.elevated,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFF5B942).withValues(alpha: 0.55),
                    ),
                  ),
                  child: Text(
                    'DEMO PREVIEW',
                    style: WorldLensTypography.mono(
                      size: 8.5,
                      weight: FontWeight.w700,
                      color: const Color(0xFFF5B942),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            event.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: WorldLensTypography.body(
              size: 11,
              color: WorldLensColors.softText,
              height: 1.35,
            ),
          ),
          if (onOpenSource != null && event.sourceUrl != null) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: onOpenSource,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _domainLabel(event.sourceUrl!) ?? 'Official site',
                    style: WorldLensTypography.mono(
                      size: 10,
                      weight: FontWeight.w600,
                      color: WorldLensColors.limePulse,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    LucideIcons.externalLink,
                    size: 11,
                    color: WorldLensColors.limePulse,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SecondaryCameraEventRow extends StatelessWidget {
  const _SecondaryCameraEventRow({
    required this.event,
    required this.now,
  });

  final VenueEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final dateText = VerifiedEventCard.formatDateRange(
      event.startTime,
      event.endTime,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: WorldLensColors.obsidian.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.calendarDays,
            size: 12,
            color: WorldLensColors.stone,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.display(
                    size: 12,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$dateText · ${event.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WorldLensTypography.mono(
                    size: 9.5,
                    color: WorldLensColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (event.isDemoPreview) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: WorldLensColors.elevated,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: const Color(0xFFF5B942).withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                'DEMO PREVIEW',
                style: WorldLensTypography.mono(
                  size: 8,
                  weight: FontWeight.w700,
                  color: const Color(0xFFF5B942),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
