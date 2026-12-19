import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../camera/venue_signage_recognizer.dart';
import '../models/venue_event.dart';
import '../places/current_venue_resolver.dart';
import '../repositories/event_repository.dart';
import '../sensors/location_session_controller.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays the currently identified venue inside the WorldLens camera view.
///
/// Explicitly distinguishes between:
/// - **Visual signage match + GPS verification** (`visualSignageAndGps`)
/// - **Geofence-based venue identity** (`geofence`), never misrepresented as
///   visual object recognition.
///
/// Also surfaces any active/upcoming verified events for the identified venue.
class CameraVenueBanner extends StatefulWidget {
  const CameraVenueBanner({
    super.key,
    required this.locationController,
    required this.currentVenueResolver,
    required this.eventRepository,
    required this.onTapVenue,
    this.signageMatch,
  });

  final LocationSessionController locationController;
  final CurrentVenueResolver currentVenueResolver;
  final EventRepository eventRepository;
  final ValueChanged<CurrentVenueMatch> onTapVenue;
  final SignageRecognitionResult? signageMatch;

  @override
  State<CameraVenueBanner> createState() => _CameraVenueBannerState();
}

class _CameraVenueBannerState extends State<CameraVenueBanner> {
  String? _loadedVenueId;
  List<VenueEvent> _events = const [];

  @override
  void initState() {
    super.initState();
    widget.locationController.addListener(_onLocationUpdate);
    _refreshEventsIfNeeded();
  }

  @override
  void didUpdateWidget(covariant CameraVenueBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locationController != widget.locationController) {
      oldWidget.locationController.removeListener(_onLocationUpdate);
      widget.locationController.addListener(_onLocationUpdate);
    }
    _refreshEventsIfNeeded();
  }

  @override
  void dispose() {
    widget.locationController.removeListener(_onLocationUpdate);
    super.dispose();
  }

  void _onLocationUpdate() {
    _refreshEventsIfNeeded();
    if (mounted) setState(() {});
  }

  CurrentVenueMatch? _activeMatch() {
    final pos = widget.locationController.position;
    if (widget.signageMatch != null && pos != null) {
      return widget.signageMatch!.toVenueMatch(pos.accuracyMeters);
    }
    return widget.currentVenueResolver.resolve(pos);
  }

  Future<void> _refreshEventsIfNeeded() async {
    final match = _activeMatch();
    final venueId = match?.venue.id;
    if (venueId == _loadedVenueId) return;
    _loadedVenueId = venueId;

    if (venueId == null) {
      if (mounted && _events.isNotEmpty) {
        setState(() => _events = const []);
      }
      return;
    }

    try {
      final result = await widget.eventRepository.fetchEventsForVenue(venueId);
      if (!mounted || _loadedVenueId != venueId) return;
      final now = DateTime.now();
      final visible =
          result.events.where((e) => !e.isEndedAt(now)).toList(growable: false);
      setState(() => _events = visible);
    } catch (_) {
      if (!mounted || _loadedVenueId != venueId) return;
      setState(() => _events = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = _activeMatch();
    if (match == null) return const SizedBox.shrink();

    final isVisual = match.method == VenueMatchMethod.visualSignageAndGps;
    final methodLabel = isVisual
        ? 'Signage matched · GPS verified'
        : 'Inside campus · Geofence';
    final primaryEvent = _events.isNotEmpty ? _events.first : null;
    final eventStatus = primaryEvent?.statusAt(DateTime.now());

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: GestureDetector(
        onTap: () => widget.onTapVenue(match),
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: WorldLensColors.obsidian.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: WorldLensColors.limePulse.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: WorldLensColors.limeDim,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isVisual
                          ? LucideIcons.scanText
                          : LucideIcons.graduationCap,
                      size: 17,
                      color: WorldLensColors.limePulse,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          match.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: WorldLensTypography.display(
                            size: 14,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          primaryEvent != null && eventStatus != null
                              ? '${primaryEvent.title} · ${eventStatus.label}'
                              : methodLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: WorldLensTypography.mono(
                            size: 10,
                            weight: FontWeight.w500,
                            color: primaryEvent != null
                                ? WorldLensColors.limePulse
                                : WorldLensColors.stone,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: WorldLensColors.stone,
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
