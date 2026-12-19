import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Fixed frosted-glass mobile bottom navigation bar matching
/// `src/components/NavigationChrome.tsx`.
class WorldLensBottomNavBar extends StatelessWidget {
  const WorldLensBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onOpenCamera,
  });

  /// Tab index within the 4 persistent destinations:
  /// 0 = Home, 1 = Explore, 2 = Saved, 3 = Profile.
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenCamera;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = bottomInset > 12 ? bottomInset : 12.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: const BoxDecoration(
            color: WorldLensColors.navSurface,
            border: Border(
              top: BorderSide(
                color: WorldLensColors.borderStrong,
                width: 1,
              ),
            ),
          ),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: _NavTabButton(
                      icon: LucideIcons.home,
                      label: 'Home',
                      isActive: currentIndex == 0,
                      onTap: () => onSelectTab(0),
                    ),
                  ),
                  Expanded(
                    child: _NavTabButton(
                      icon: LucideIcons.compass,
                      label: 'Explore',
                      isActive: currentIndex == 1,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                  Expanded(
                    child: _CenterLensButton(onTap: onOpenCamera),
                  ),
                  Expanded(
                    child: _NavTabButton(
                      icon: LucideIcons.bookmark,
                      label: 'Saved',
                      isActive: currentIndex == 2,
                      onTap: () => onSelectTab(2),
                    ),
                  ),
                  Expanded(
                    child: _NavTabButton(
                      icon: LucideIcons.user,
                      label: 'Profile',
                      isActive: currentIndex == 3,
                      onTap: () => onSelectTab(3),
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

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      splashColor: WorldLensColors.limeDim,
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive
                  ? WorldLensColors.limePulse
                  : WorldLensColors.subtleIcon,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: WorldLensTypography.body(
                size: 10,
                weight: FontWeight.w500,
                letterSpacing: -0.01,
                color: isActive
                    ? WorldLensColors.warmWhite
                    : WorldLensColors.subtleIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterLensButton extends StatefulWidget {
  const _CenterLensButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CenterLensButton> createState() => _CenterLensButtonState();
}

class _CenterLensButtonState extends State<_CenterLensButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open WorldLens camera preview',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: _pressed ? 0.94 : 1.0,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _pressed
                        ? WorldLensColors.limeHover
                        : WorldLensColors.limePulse,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x47C6F135), // rgba(198, 241, 53, 0.28)
                        blurRadius: 20,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.scan,
                    size: 20,
                    color: WorldLensColors.obsidian,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'WorldLens',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WorldLensTypography.body(
                  size: 10,
                  weight: FontWeight.w500,
                  letterSpacing: -0.01,
                  color: WorldLensColors.limePulse,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
