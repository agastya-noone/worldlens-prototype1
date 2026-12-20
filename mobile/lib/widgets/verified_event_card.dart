import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/venue_event.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Displays a verified or `DEMO PREVIEW` [VenueEvent] with IST-accurate date
/// ranges, distinct category styling, expandable schedule/details, honest
/// registration state, and a lightweight calendar-copy action.
class VerifiedEventCard extends StatefulWidget {
  const VerifiedEventCard({
    super.key,
    required this.event,
    this.now,
    this.onTap,
    this.onOpenSource,
    this.initiallyExpanded = false,
  });

  final VenueEvent event;
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onOpenSource;
  final bool initiallyExpanded;

  /// Converts UTC timestamps to Asia/Kolkata (IST, UTC+05:30) wall-clock time
  /// while preserving local date-only values (e.g. `DateTime(2026, 12, 19)`).
  static DateTime toIst(DateTime value) {
    if (!value.isUtc) return value;
    return value.add(const Duration(hours: 5, minutes: 30));
  }

  /// Formats an event date range in IST without inventing clock times.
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
    final s = toIst(start);
    final e = toIst(end);
    final startMonth = months[s.month - 1];
    final endMonth = months[e.month - 1];

    if (s.year == e.year && s.month == e.month && s.day == e.day) {
      return '$startMonth ${s.day}, ${s.year}';
    }
    if (s.year == e.year && s.month == e.month) {
      return '$startMonth ${s.day}–${e.day}, ${s.year}';
    }
    if (s.year == e.year) {
      return '$startMonth ${s.day} – $endMonth ${e.day}, ${s.year}';
    }
    return '$startMonth ${s.day}, ${s.year} – $endMonth ${e.day}, ${e.year}';
  }

  static String? _domainLabel(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.host.isEmpty) return null;
    final host = uri.host.toLowerCase();
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  @override
  State<VerifiedEventCard> createState() => _VerifiedEventCardState();
}

class _VerifiedEventCardState extends State<VerifiedEventCard> {
  static const Color _demoAmber = Color(0xFFF5B942);
  late bool _expanded;
  bool _calendarCopied = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  ({Color accent, IconData icon}) _categoryStyle(String category) {
    final c = category.toLowerCase();
    if (c.contains('cultural') ||
        c.contains('entertainment') ||
        c.contains('festival')) {
      return (
        accent: const Color(0xFFE879F9),
        icon: LucideIcons.music,
      );
    }
    if (c.contains('innovation') || c.contains('community')) {
      return (
        accent: const Color(0xFF38BDF8),
        icon: LucideIcons.sparkles,
      );
    }
    if (c.contains('coding') ||
        c.contains('hackathon') ||
        c.contains('tech')) {
      return (
        accent: WorldLensColors.limePulse,
        icon: LucideIcons.cpu,
      );
    }
    return (
      accent: WorldLensColors.limePulse,
      icon: LucideIcons.calendar,
    );
  }

  Future<void> _copyCalendarEntry(String dateLabel) async {
    final event = widget.event;
    final buffer = StringBuffer()
      ..writeln(event.title)
      ..writeln('Date: $dateLabel');
    if (event.timeLabel != null && event.timeLabel!.isNotEmpty) {
      buffer.writeln('Time: ${event.timeLabel}');
    }
    if (event.venueName != null && event.venueName!.isNotEmpty) {
      buffer.writeln('Venue: ${event.venueName}');
    }
    buffer.writeln('Category: ${event.category}');
    if (event.isDemoPreview) {
      buffer.writeln('Notice: DEMO PREVIEW (not officially confirmed)');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!mounted) return;
    setState(() => _calendarCopied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _calendarCopied = false);
      }
    });
  }

  void _handleCardTap() {
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      setState(() => _expanded = !_expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final instant = widget.now ?? DateTime.now();
    final status = event.statusAt(instant);
    final isActive = status == EventStatus.active;
    final isEnded = status == EventStatus.ended;
    final style = _categoryStyle(event.category);

    final statusColor = isActive
        ? WorldLensColors.limePulse
        : (isEnded ? WorldLensColors.muted : WorldLensColors.warmWhite);

    final statusBg = isActive
        ? WorldLensColors.limeDim
        : (isEnded ? WorldLensColors.graphite : WorldLensColors.elevated);

    final dateLabel =
        VerifiedEventCard.formatDateRange(event.startTime, event.endTime);

    return Material(
      color: WorldLensColors.charcoal,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: _handleCardTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? WorldLensColors.limePulse.withValues(alpha: 0.45)
                  : (event.isDemoPreview
                      ? _demoAmber.withValues(alpha: 0.25)
                      : WorldLensColors.borderDefault),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subtle top category accent bar
                Container(
                  height: 3,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        style.accent.withValues(alpha: 0.85),
                        style.accent.withValues(alpha: 0.15),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badges row: Status + Verified / DEMO PREVIEW + Category
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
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
                                      weight: FontWeight.w600,
                                      color: WorldLensColors.warmWhite,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (event.isDemoPreview)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _demoAmber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: _demoAmber.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                'DEMO PREVIEW',
                                style: WorldLensTypography.mono(
                                  size: 9.5,
                                  weight: FontWeight.w700,
                                  color: _demoAmber,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: style.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(style.icon, size: 11, color: style.accent),
                                const SizedBox(width: 4),
                                Text(
                                  event.category,
                                  style: WorldLensTypography.mono(
                                    size: 9.5,
                                    color: style.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Strong title hierarchy
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              event.title,
                              style: WorldLensTypography.display(
                                size: 19,
                                weight: FontWeight.w600,
                                letterSpacing: -0.02,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _expanded
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: 16,
                            color: WorldLensColors.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Short description (full when expanded)
                      Text(
                        event.description,
                        maxLines: _expanded ? null : 2,
                        overflow: _expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: WorldLensTypography.body(
                          size: 13,
                          color: WorldLensColors.softText,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date range, optional IST time, and venue name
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
                          if (event.timeLabel != null &&
                              event.timeLabel!.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.clock,
                                  size: 13,
                                  color: WorldLensColors.muted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  event.timeLabel!,
                                  style: WorldLensTypography.mono(
                                    size: 11,
                                    color: WorldLensColors.softText,
                                  ),
                                ),
                              ],
                            ),
                          if (event.venueName != null &&
                              event.venueName!.isNotEmpty)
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

                      // Expandable details & schedule section
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: _expanded
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: WorldLensColors.obsidian
                                        .withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: WorldLensColors.borderDefault,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (event.scheduleNotes.isNotEmpty) ...[
                                        Text(
                                          'SUGGESTED SCHEDULE (IST)',
                                          style: WorldLensTypography.mono(
                                            size: 9.5,
                                            weight: FontWeight.w600,
                                            color: WorldLensColors.stone,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        for (final note in event.scheduleNotes)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '• ',
                                                  style:
                                                      WorldLensTypography.body(
                                                    size: 12,
                                                    color: style.accent,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    note,
                                                    style: WorldLensTypography
                                                        .body(
                                                      size: 12,
                                                      color: WorldLensColors
                                                          .softText,
                                                      height: 1.35,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        const SizedBox(height: 8),
                                      ],
                                      if (event.isDemoPreview &&
                                          event.registrationUrl == null)
                                        Text(
                                          'Registration details unavailable in demo',
                                          style: WorldLensTypography.body(
                                            size: 11,
                                            color: _demoAmber,
                                          ),
                                        ),
                                      const SizedBox(height: 8),
                                      TextButton.icon(
                                        onPressed: () =>
                                            _copyCalendarEntry(dateLabel),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              WorldLensColors.limePulse,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        icon: Icon(
                                          _calendarCopied
                                              ? LucideIcons.check
                                              : LucideIcons.calendarPlus,
                                          size: 14,
                                        ),
                                        label: Text(
                                          _calendarCopied
                                              ? 'Event details copied'
                                              : 'Add to calendar (copy details)',
                                          style: WorldLensTypography.body(
                                            size: 11,
                                            weight: FontWeight.w600,
                                            color: WorldLensColors.limePulse,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 12),

                      // Source attribution + external official link (only when real)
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
                          if (widget.onOpenSource != null &&
                              event.sourceUrl != null) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: widget.onOpenSource,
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
                                      VerifiedEventCard._domainLabel(
                                            event.sourceUrl!,
                                          ) ??
                                          'Official site',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
