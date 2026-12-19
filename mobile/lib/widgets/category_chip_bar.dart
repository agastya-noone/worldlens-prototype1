import 'package:material_ui/material_ui.dart';

import '../models/venue.dart';
import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Horizontally scrollable venue/event category chip bar matching the
/// Home and Explore filter strips in the React prototype.
class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final List<VenueCategory> categories;
  final VenueCategory selected;
  final ValueChanged<VenueCategory> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isActive = category == selected;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(category),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive
                      ? WorldLensColors.limePulse
                      : WorldLensColors.surfaceInput,
                  borderRadius: BorderRadius.circular(12),
                  border: isActive
                      ? null
                      : Border.all(color: WorldLensColors.borderDefault),
                ),
                child: Text(
                  category.label,
                  style: WorldLensTypography.body(
                    size: 13,
                    weight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive
                        ? WorldLensColors.obsidian
                        : WorldLensColors.stone,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
