import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../models/event.dart';
import '../models/venue.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import 'media_image.dart';

/// Circular frosted bookmark action button overlaid on event cards.
class BookmarkActionButton extends StatelessWidget {
  const BookmarkActionButton({
    super.key,
    required this.isSaved,
    required this.onTap,
    this.size = 40,
    this.filledBackground = true,
  });

  final bool isSaved;
  final VoidCallback onTap;
  final double size;
  final bool filledBackground;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      LucideIcons.bookmark,
      size: 16,
      color: isSaved
          ? WorldLensColors.limePulse
          : (filledBackground
              ? WorldLensColors.warmWhite
              : WorldLensColors.subtleIcon),
      fill: isSaved ? 1.0 : 0.0,
    );

    if (!filledBackground) {
      return Semantics(
        button: true,
        label: isSaved ? 'Remove bookmark' : 'Save event',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: icon),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: isSaved ? 'Remove bookmark' : 'Save event',
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: WorldLensColors.obsidian.withValues(alpha: 0.62),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: WorldLensColors.borderElevated,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Large horizontal featured card matching the HomeScreen carousel.
class FeaturedEventCard extends StatelessWidget {
  const FeaturedEventCard({
    super.key,
    required this.event,
    required this.venue,
    required this.isSaved,
    required this.isHero,
    required this.onToggleSave,
    required this.onTap,
  });

  final WorldLensEvent event;
  final Venue venue;
  final bool isSaved;
  final bool isHero;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: WorldLensColors.charcoal,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: WorldLensColors.borderDefault),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaImage(
                    assetPath: event.imageAsset,
                    fallbackLabel: venue.name,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Color(0xF20E0F0D), // 95%
                          Color(0x6B0E0F0D), // 42%
                          Color(0x1A0E0F0D), // 10%
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                event.isHappeningNow
                                    ? 'Happening now · ${event.timeRange}'
                                    : '${event.dateLabel} · ${event.timeRange}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: WorldLensTypography.body(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: event.isHappeningNow
                                      ? WorldLensColors.limePulse
                                      : WorldLensColors.warmWhite
                                          .withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            BookmarkActionButton(
                              isSaved: isSaved,
                              onTap: onToggleSave,
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: WorldLensTypography.display(
                            size: isHero ? 23 : 20,
                            weight: FontWeight.w600,
                            height: 1.15,
                            letterSpacing: -0.02,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            Text(
                              venue.name,
                              style: WorldLensTypography.body(
                                size: 12,
                                color: WorldLensColors.softText,
                              ),
                            ),
                            Text(
                              '·',
                              style: WorldLensTypography.body(
                                size: 12,
                                color: WorldLensColors.muted,
                              ),
                            ),
                            Text(
                              WorldLensMockData.formatDistance(
                                venue.distanceMeters,
                              ),
                              style: WorldLensTypography.mono(
                                size: 12,
                                color: WorldLensColors.softText,
                              ),
                            ),
                            Text(
                              '·',
                              style: WorldLensTypography.body(
                                size: 12,
                                color: WorldLensColors.muted,
                              ),
                            ),
                            Text(
                              event.priceLabel,
                              style: WorldLensTypography.body(
                                size: 12,
                                color: WorldLensColors.softText,
                              ),
                            ),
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
      ),
    );
  }
}

/// Vertical editorial card for the "Happening now" section.
class LiveEventCard extends StatelessWidget {
  const LiveEventCard({
    super.key,
    required this.event,
    required this.venue,
    required this.isSaved,
    required this.onToggleSave,
    required this.onTap,
  });

  final WorldLensEvent event;
  final Venue venue;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: WorldLensColors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MediaImage(
                        assetPath: event.imageAsset,
                        fallbackLabel: venue.name,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Color(0x99151713),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: BookmarkActionButton(
                          isSaved: isSaved,
                          onTap: onToggleSave,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Now',
                            style: WorldLensTypography.body(
                              size: 12,
                              weight: FontWeight.w500,
                              color: WorldLensColors.limePulse,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '·',
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.muted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            event.timeRange,
                            style: WorldLensTypography.mono(
                              size: 12,
                              color: WorldLensColors.stone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.title,
                        style: WorldLensTypography.display(
                          size: 18,
                          weight: FontWeight.w600,
                          height: 1.25,
                          letterSpacing: -0.015,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WorldLensTypography.body(
                          size: 13,
                          color: WorldLensColors.stone,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.only(top: 14),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: WorldLensColors.borderSubtle,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${venue.name} · ',
                                      style: WorldLensTypography.body(
                                        size: 12,
                                        color: WorldLensColors.stone,
                                      ),
                                    ),
                                    TextSpan(
                                      text: WorldLensMockData.formatDistance(
                                        venue.distanceMeters,
                                      ),
                                      style: WorldLensTypography.mono(
                                        size: 12,
                                        color: WorldLensColors.stone,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              event.priceLabel,
                              style: WorldLensTypography.body(
                                size: 12,
                                weight: FontWeight.w600,
                                color: WorldLensColors.warmWhite,
                              ),
                            ),
                          ],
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
    );
  }
}

/// Quieter compact row card for the "Upcoming next" section.
class UpcomingEventRow extends StatelessWidget {
  const UpcomingEventRow({
    super.key,
    required this.event,
    required this.venue,
    required this.isSaved,
    required this.onToggleSave,
    required this.onTap,
  });

  final WorldLensEvent event;
  final Venue venue;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final startTime = event.timeRange.split('–').first.trim();

    return Container(
      decoration: BoxDecoration(
        color: WorldLensColors.charcoal.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WorldLensColors.borderSubtle),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: MediaImage(
                      assetPath: event.imageAsset,
                      fallbackLabel: venue.name,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${event.dateLabel} · $startTime',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: WorldLensTypography.mono(
                                size: 12,
                                color: WorldLensColors.stone,
                              ),
                            ),
                          ),
                          BookmarkActionButton(
                            isSaved: isSaved,
                            onTap: onToggleSave,
                            size: 32,
                            filledBackground: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WorldLensTypography.display(
                          size: 15,
                          weight: FontWeight.w600,
                          height: 1.28,
                          letterSpacing: -0.01,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            venue.name,
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.subtleIcon,
                            ),
                          ),
                          Text(
                            '·',
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.muted,
                            ),
                          ),
                          Text(
                            WorldLensMockData.formatDistance(
                              venue.distanceMeters,
                            ),
                            style: WorldLensTypography.mono(
                              size: 12,
                              color: WorldLensColors.subtleIcon,
                            ),
                          ),
                          Text(
                            '·',
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.muted,
                            ),
                          ),
                          Text(
                            event.priceLabel,
                            style: WorldLensTypography.body(
                              size: 12,
                              color: WorldLensColors.softText,
                            ),
                          ),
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
