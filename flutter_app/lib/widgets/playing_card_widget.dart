import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/card_model.dart';

class PlayingCardWidget extends StatelessWidget {
  final PlayingCard card;
  final double width;
  final double height;
  final bool isPlayable;
  final VoidCallback? onTap;

  const PlayingCardWidget({
    super.key,
    required this.card,
    this.width = 64,
    this.height = 94,
    this.isPlayable = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        card.isRed ? const Color(0xFFD32F2F) : const Color(0xFF1A1F2C);
    final radius = (width * 0.15).clamp(6.0, 12.0);
    final cornerInset = (width * 0.08).clamp(3.0, 6.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isPlayable && onTap != null
          ? () {
              HapticFeedback.lightImpact();
              onTap!();
            }
          : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: isPlayable ? 1.0 : 0.45,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFFDFCF8),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: isPlayable
                  ? const Color(0xFFD4AF37).withValues(alpha: 0.8)
                  : Colors.black26,
              width: isPlayable ? 1.3 : 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: cornerInset,
                left: cornerInset + 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      card.rankLabel,
                      style: TextStyle(
                        color: color,
                        fontSize: width * 0.24,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      card.suitSymbol,
                      style: TextStyle(
                        color: color,
                        fontSize: width * 0.22,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: Text(
                  card.suitSymbol,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.9),
                    fontSize: width * 0.46,
                  ),
                ),
              ),
              Positioned(
                bottom: cornerInset,
                right: cornerInset + 1,
                child: Transform.rotate(
                  angle: 3.14159,
                  child: Text(
                    card.rankLabel,
                    style: TextStyle(
                      color: color,
                      fontSize: width * 0.20,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
