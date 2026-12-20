import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/venue_event.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays a verified [VenueEvent] with its exact published dates, calculated
/// lifecycle status (`Happening now`, `Upcoming`, or `Ended`), venue name,
/// verification badge, and source attribution.
class VerifiedEventCard extends StatelessWidget {
  const VerifiedEventCard({
    super.key,
    required this.event,
    this.now,
    this.onTap,
    this.onOpenSource,
  });

  final VenueEvent event;
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onOpenSource;

  @override
  Widget build(BuildContext context) {
    final instant = now ?? DateTime.now();
    final status = event.statusAt(instant);
    final isActive = status == EventStatus.active;
    final isEnded = status == EventStatus.ended;

    final statusColor = isActive
        ? WorldLensColors.limePulse
        : (isEnded ? WorldLensColors.muted : WorldLensColors.warmWhite);

    final statusBg = isActive
        ? WorldLensColors.limeDim
        : (isEnded
            ? WorldLensColors.graphite
            : WorldLensColors.elevated);

    final dateLabel = formatDateRange(event.startTime, event.endTime);

    return Material(
      color: WorldLensColors.charcoal,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? WorldLensColors.limePulse.withValues(alpha: 0.35)
                  : WorldLensColors.borderDefault,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      status.label,
                      style: WorldLensTypography.mono(
                        size: 10,
                        weight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (event.isVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: WorldLensColors.graphite,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: WorldLensColors.borderDefault,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.badgeCheck,
                            size: 11,
                            color: WorldLensColors.limePulse,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: WorldLensTypography.body(
                              size: 10,
                              weight: FontWeight.w500,
                              color: WorldLensColors.warmWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      event.category,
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
              const SizedBox(height: 12),
              Text(
                event.title,
                style: WorldLensTypography.display(
                  size: 19,
                  weight: FontWeight.w600,
                  letterSpacing: -0.02,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                event.description,
                style: WorldLensTypography.body(
                  size: 13,
                  color: WorldLensColors.softText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.calendar,
                        size: 13,
                        color: WorldLensColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        dateLabel,
                        style: WorldLensTypography.mono(
                          size: 11,
                          color: WorldLensColors.warmWhite,
                        ),
                      ),
                    ],
                  ),
                  if (event.venueName != null && event.venueName!.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.mapPin,
                          size: 13,
                          color: WorldLensColors.muted,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            event.venueName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WorldLensTypography.body(
                              size: 11,
                              color: WorldLensColors.stone,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Source: ${event.dataSource}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WorldLensTypography.body(
                        size: 10,
                        color: WorldLensColors.muted,
                      ),
                    ),
                  ),
                  if (onOpenSource != null && event.sourceUrl != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onOpenSource,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: WorldLensColors.limeDim,
                          borderRadius: BorderRadius.circular(99),
                        ),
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
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _domainLabel(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.host.isEmpty) return null;
    final host = uri.host.toLowerCase();
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  /// Formats an event date range without inventing clock times.
  static String formatDateRange(DateTime start, DateTime end) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final startMonth = months[start.month - 1];
    final endMonth = months[end.month - 1];

    if (start.year == end.year &&
        start.month == end.month &&
        start.day == end.day) {
      return '$startMonth ${start.day}, ${start.year}';
    }
    if (start.year == end.year && start.month == end.month) {
      return '$startMonth ${start.day}–${end.day}, ${start.year}';
    }
    if (start.year == end.year) {
      return '$startMonth ${start.day} – $endMonth ${end.day}, ${start.year}';
    }
    return '$startMonth ${start.day}, ${start.year} – $endMonth ${end.day}, ${end.year}';
  }
}
