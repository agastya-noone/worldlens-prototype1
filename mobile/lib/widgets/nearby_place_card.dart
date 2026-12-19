import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/nearby_place.dart';
import '../places/geo_math.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';
import 'nearby_place_icon.dart';

/// Card displaying a real nearby OpenStreetMap venue sorted by distance,
/// with optional bookmark action.
class NearbyPlaceCard extends StatelessWidget {
  const NearbyPlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.isSaved = false,
    this.onToggleSave,
  });

  final NearbyPlace place;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final bearing = place.bearingDegrees.round() % 360;
    final cardinal = GeoMath.cardinalFromBearing(place.bearingDegrees);

    return Container(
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
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: WorldLensColors.graphite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: WorldLensColors.borderStrong),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    iconForPlaceCategory(place.category),
                    size: 20,
                    color: WorldLensColors.limePulse,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              place.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: WorldLensTypography.display(
                                size: 16,
                                weight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: WorldLensColors.surfaceInput,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: WorldLensColors.borderControl,
                              ),
                            ),
                            child: Text(
                              GeoMath.formatDistance(place.distanceMeters),
                              style: WorldLensTypography.mono(
                                size: 11,
                                weight: FontWeight.w500,
                                color: WorldLensColors.limePulse,
                              ),
                            ),
                          ),
                          if (onToggleSave != null) ...[
                            const SizedBox(width: 4),
                            Semantics(
                              button: true,
                              label: isSaved
                                  ? 'Remove saved venue'
                                  : 'Save venue',
                              child: InkWell(
                                onTap: onToggleSave,
                                customBorder: const CircleBorder(),
                                child: SizedBox(
                                  width: 32,
                                  height: 28,
                                  child: Icon(
                                    LucideIcons.bookmark,
                                    size: 16,
                                    color: isSaved
                                        ? WorldLensColors.limePulse
                                        : WorldLensColors.subtleIcon,
                                    fill: isSaved ? 1.0 : 0.0,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            place.rawCategoryLabel,
                            style: WorldLensTypography.body(
                              size: 12,
                              weight: FontWeight.w500,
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
                            '$bearing° $cardinal',
                            style: WorldLensTypography.mono(
                              size: 11,
                              color: WorldLensColors.stone,
                            ),
                          ),
                        ],
                      ),
                      if (place.address != null ||
                          place.openingHours != null) ...[
                        const SizedBox(height: 8),
                        if (place.address != null)
                          Row(
                            children: [
                              const Icon(
                                LucideIcons.mapPin,
                                size: 12,
                                color: WorldLensColors.muted,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  place.address!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: WorldLensTypography.body(
                                    size: 12,
                                    color: WorldLensColors.stone,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (place.openingHours != null) ...[
                          if (place.address != null) const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                LucideIcons.clock,
                                size: 12,
                                color: WorldLensColors.muted,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  place.openingHours!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: WorldLensTypography.mono(
                                    size: 11,
                                    color: WorldLensColors.stone,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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
