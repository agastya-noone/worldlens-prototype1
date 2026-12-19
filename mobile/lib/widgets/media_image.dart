import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Asset image wrapper with bounded memory decode sizing (`cacheWidth`) and a
/// styled dark gradient fallback matching `src/components/MediaImage.tsx`.
class MediaImage extends StatelessWidget {
  const MediaImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.fallbackLabel,
    this.maxCacheWidth = 1024,
  });

  final String assetPath;
  final BoxFit fit;
  final String? fallbackLabel;
  final int maxCacheWidth;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final targetWidth = constraints.hasBoundedWidth && constraints.maxWidth > 0
            ? (constraints.maxWidth * dpr).round().clamp(120, maxCacheWidth)
            : maxCacheWidth;

        return Image.asset(
          assetPath,
          fit: fit,
          cacheWidth: targetWidth,
          errorBuilder: (context, error, stackTrace) {
            return DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF23261F),
                    Color(0xFF191B16),
                    Color(0xFF111310),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.mapPin,
                      size: 22,
                      color: WorldLensColors.limePulse.withValues(alpha: 0.7),
                    ),
                    if (fallbackLabel != null) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          fallbackLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: WorldLensTypography.body(
                            size: 11,
                            color: WorldLensColors.stone,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
