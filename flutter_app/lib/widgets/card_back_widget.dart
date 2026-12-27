import 'package:flutter/material.dart';

/// Matte linen-finish symmetrical playing card back with crisp white paper edge
/// and fine antique-gold filigree on deep royal navy cardstock.
class CardBackWidget extends StatelessWidget {
  final double width;
  final double height;

  const CardBackWidget({
    super.key,
    this.width = 40,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    final radius = (width * 0.085).clamp(3.0, 7.0);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F3),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: const Color(0xFFCCC5B8),
          width: 0.7,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 2.5,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all((width * 0.07).clamp(1.8, 3.5)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1.5).clamp(1.5, 5.5)),
        child: CustomPaint(
          painter: _MatteBackPainter(),
          child: Center(
            child: Container(
              width: width * 0.40,
              height: width * 0.40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0C1A33),
                border: Border.all(
                  color: const Color(0xFFC8A754).withValues(alpha: 0.85),
                  width: 0.8,
                ),
              ),
              child: Center(
                child: Text(
                  '♠',
                  style: TextStyle(
                    color: const Color(0xFFD9BC6C),
                    fontSize: width * 0.22,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatteBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Flat matte royal navy ink
    canvas.drawRect(rect, Paint()..color = const Color(0xFF0E1F3D));

    // Fine antique-gold diamond lattice
    final latticePaint = Paint()
      ..color = const Color(0xFFC8A754).withValues(alpha: 0.20)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;

    final step = (size.width * 0.25).clamp(5.5, 13.0);
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        latticePaint,
      );
      canvas.drawLine(
        Offset(x + size.height, 0),
        Offset(x, size.height),
        latticePaint,
      );
    }

    // Double matte gold border
    final framePaint = Paint()
      ..color = const Color(0xFFC8A754).withValues(alpha: 0.72)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawRect(rect.deflate(1.4), framePaint);
    canvas.drawRect(rect.deflate(3.2), framePaint..strokeWidth = 0.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
