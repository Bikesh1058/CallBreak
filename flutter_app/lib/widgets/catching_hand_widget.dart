import 'package:flutter/material.dart';

/// Back layer of the single hand holding the card fan (matching real-life grip):
/// curled fingertips (index, middle, ring, pinky) peeking out along the
/// bottom-left edge behind the fanned cards.
class HoldingHandBackWidget extends StatelessWidget {
  final double width;
  final double height;

  const HoldingHandBackWidget({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _HoldingHandBackPainter()),
    );
  }
}

/// Front layer of the single hand holding the card fan:
/// palm heel & wrist rising from the bottom-center with the thumb pressing
/// upward against the front lower-center of the fanned cards.
class HoldingThumbFrontWidget extends StatelessWidget {
  final double width;
  final double height;
  final bool isPinching;

  const HoldingThumbFrontWidget({
    super.key,
    required this.width,
    required this.height,
    this.isPinching = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      offset: isPinching ? const Offset(0, -0.05) : Offset.zero,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _HoldingThumbFrontPainter()),
      ),
    );
  }
}

class _HoldingHandBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.34)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final fingerSkin = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFFE0AF8B),
          Color(0xFFC38A64),
          Color(0xFF9C6644),
        ],
      ).createShader(Offset.zero & size);

    final creasePaint = Paint()
      ..color = const Color(0xFF6E4228).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    // 3 curled fingertips (middle, ring, pinky) tucked on the bottom-left
    // behind the card fan, just like in the reference photo.
    final fingers = [
      Rect.fromLTWH(w * 0.04, h * 0.14, w * 0.36, h * 0.22),
      Rect.fromLTWH(w * 0.08, h * 0.38, w * 0.35, h * 0.21),
      Rect.fromLTWH(w * 0.14, h * 0.61, w * 0.32, h * 0.19),
    ];

    for (final rect in fingers) {
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.height * 0.48),
      );
      canvas.drawRRect(rrect.shift(const Offset(0, 2)), shadowPaint);
      canvas.drawRRect(rrect, fingerSkin);
      canvas.drawRRect(rrect, creasePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HoldingThumbFrontPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final skinPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEBC09C),
          Color(0xFFD59D76),
          Color(0xFFB37953),
        ],
      ).createShader(Offset.zero & size);

    final outlinePaint = Paint()
      ..color = const Color(0xFF7B4D31).withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    // Single right-hand silhouette: wrist -> palm heel -> upright thumb
    // pressing cleanly onto the lower-center of the fanned cards.
    final handPath = Path()
      ..moveTo(w * 0.34, h)
      // Left side of wrist curving up into the thumb
      ..quadraticBezierTo(w * 0.34, h * 0.72, w * 0.36, h * 0.52)
      ..quadraticBezierTo(w * 0.32, h * 0.30, w * 0.36, h * 0.12)
      // Rounded thumb tip
      ..quadraticBezierTo(w * 0.46, h * 0.01, w * 0.58, h * 0.12)
      // Right side of thumb descending into the palm heel
      ..quadraticBezierTo(w * 0.64, h * 0.30, w * 0.68, h * 0.44)
      ..quadraticBezierTo(w * 0.88, h * 0.54, w * 0.84, h * 0.72)
      ..quadraticBezierTo(w * 0.78, h * 0.86, w * 0.70, h)
      ..close();

    canvas.drawPath(handPath.shift(const Offset(1, 3)), shadowPaint);
    canvas.drawPath(handPath, skinPaint);
    canvas.drawPath(handPath, outlinePaint);

    // Subtle thumb knuckle crease
    final creasePaint = Paint()
      ..color = const Color(0xFF8C593B).withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.34),
        width: w * 0.22,
        height: h * 0.08,
      ),
      0.15,
      2.8,
      false,
      creasePaint,
    );

    // Realistic oval thumbnail at the top of the upright thumb
    final nailPaint = Paint()
      ..color = const Color(0xFFF6DEC9).withValues(alpha: 0.78);
    final nailRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.16),
        width: w * 0.17,
        height: h * 0.15,
      ),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(nailRect, nailPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
