import 'package:material_ui/material_ui.dart';

import '../theme/worldlens_colors.dart';

/// Vector brand logo matching `src/components/BrandMark.tsx`.
///
/// Renders the physical plane frame corners, intersecting aperture ring,
/// and central Lime Pulse focal dot using a 40x40 coordinate system.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 28,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BrandMarkPainter(),
        isComplex: false,
        willChange: false,
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 40.0;
    final scaleY = size.height / 40.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final cornerPaint = Paint()
      ..color = WorldLensColors.warmWhite.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Top-left corner: M8 14 V10.5 C8 9.11929 9.11929 8 10.5 8 H14
    final topLeft = Path()
      ..moveTo(8, 14)
      ..lineTo(8, 10.5)
      ..cubicTo(8, 9.11929, 9.11929, 8, 10.5, 8)
      ..lineTo(14, 8);
    canvas.drawPath(topLeft, cornerPaint);

    // Top-right corner: M26 8 H29.5 C30.8807 8 32 9.11929 32 10.5 V14
    final topRight = Path()
      ..moveTo(26, 8)
      ..lineTo(29.5, 8)
      ..cubicTo(30.8807, 8, 32, 9.11929, 32, 10.5)
      ..lineTo(32, 14);
    canvas.drawPath(topRight, cornerPaint);

    // Bottom-right corner: M32 26 V29.5 C32 30.8807 30.8807 32 29.5 32 H26
    final bottomRight = Path()
      ..moveTo(32, 26)
      ..lineTo(32, 29.5)
      ..cubicTo(32, 30.8807, 30.8807, 32, 29.5, 32)
      ..lineTo(26, 32);
    canvas.drawPath(bottomRight, cornerPaint);

    // Bottom-left corner: M14 32 H10.5 C9.11929 32 8 30.8807 8 29.5 V26
    final bottomLeft = Path()
      ..moveTo(14, 32)
      ..lineTo(10.5, 32)
      ..cubicTo(9.11929, 32, 8, 30.8807, 8, 29.5)
      ..lineTo(8, 26);
    canvas.drawPath(bottomLeft, cornerPaint);

    // Outer aperture ring representing physical + digital layer
    final ringPaint = Paint()
      ..color = WorldLensColors.warmWhite.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(const Offset(20, 20), 8.25, ringPaint);

    // Central Lime Pulse focal point
    final corePaint = Paint()
      ..color = WorldLensColors.limePulse
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(20, 20), 3.4, corePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
