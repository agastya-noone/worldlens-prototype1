import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/worldlens_colors.dart';
import '../theme/worldlens_theme.dart';

/// Frosted circular HUD control button used on the live camera screen.
class CameraHudButton extends StatelessWidget {
  const CameraHudButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: WorldLensColors.obsidian.withValues(alpha: 0.72),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: WorldLensColors.borderElevated),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: WorldLensColors.warmWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark glass card for camera loading, permission, unavailable, and error states.
class CameraStateCard extends StatelessWidget {
  const CameraStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.primaryLabel,
    this.onPrimaryTap,
    this.secondaryLabel,
    this.onSecondaryTap,
    this.steps,
  });

  final Widget icon;
  final String title;
  final String message;
  final String? primaryLabel;
  final VoidCallback? onPrimaryTap;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryTap;
  final String? steps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: WorldLensColors.charcoal.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: WorldLensColors.borderGlass),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: WorldLensTypography.display(
                      size: 21,
                      weight: FontWeight.w600,
                      letterSpacing: -0.02,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: WorldLensTypography.body(
                      size: 13,
                      color: WorldLensColors.stone,
                      height: 1.55,
                    ),
                  ),
                  if (steps != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: WorldLensColors.obsidian.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: WorldLensColors.borderControl),
                      ),
                      child: Text(
                        steps!,
                        textAlign: TextAlign.center,
                        style: WorldLensTypography.mono(
                          size: 11,
                          color: WorldLensColors.softText,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  if (primaryLabel != null && onPrimaryTap != null) ...[
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: onPrimaryTap,
                      child: Text(primaryLabel!),
                    ),
                  ],
                  if (secondaryLabel != null && onSecondaryTap != null) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: onSecondaryTap,
                      child: Text(
                        secondaryLabel!,
                        style: WorldLensTypography.body(
                          size: 13,
                          weight: FontWeight.w500,
                          color: WorldLensColors.stone,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle corner framing brackets overlaid around the WorldLens viewfinder.
class ViewfinderCornerBrackets extends StatelessWidget {
  const ViewfinderCornerBrackets({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ViewfinderBracketsPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _ViewfinderBracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const length = 24.0;
    const radius = 6.0;

    final topPaint = Paint()
      ..color = WorldLensColors.warmWhite.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final bottomPaint = Paint()
      ..color = WorldLensColors.warmWhite.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, length)
        ..lineTo(0, radius)
        ..quadraticBezierTo(0, 0, radius, 0)
        ..lineTo(length, 0),
      topPaint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - length, 0)
        ..lineTo(size.width - radius, 0)
        ..quadraticBezierTo(size.width, 0, size.width, radius)
        ..lineTo(size.width, length),
      topPaint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - length)
        ..lineTo(0, size.height - radius)
        ..quadraticBezierTo(0, size.height, radius, size.height)
        ..lineTo(length, size.height),
      bottomPaint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - length, size.height)
        ..lineTo(size.width - radius, size.height)
        ..quadraticBezierTo(
          size.width,
          size.height,
          size.width,
          size.height - radius,
        )
        ..lineTo(size.width, size.height - length),
      bottomPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
