import 'package:flutter/material.dart';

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
    final radius = (width * 0.16).clamp(4.0, 10.0);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFDFCF8),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.7),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all((width * 0.08).clamp(2.0, 4.0)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular((radius - 2).clamp(2.0, 8.0)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7B1626),
              Color(0xFF4A0C16),
            ],
          ),
          border: Border.all(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
            width: 0.8,
          ),
        ),
        child: Center(
          child: Text(
            '♠',
            style: TextStyle(
              color: const Color(0xFFFFD54F).withValues(alpha: 0.85),
              fontSize: width * 0.36,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
