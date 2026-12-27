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

    return GestureDetector(
      onTap: isPlayable && onTap != null
          ? () {
              HapticFeedback.lightImpact();
              onTap!();
            }
          : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: isPlayable ? 1.0 : 0.45,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFFFDFCF8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isPlayable
                  ? const Color(0xFFD4AF37).withValues(alpha: 0.8)
                  : Colors.black26,
              width: isPlayable ? 1.4 : 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 5,
                left: 6,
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
                    fontSize: width * 0.48,
                  ),
                ),
              ),
              Positioned(
                bottom: 5,
                right: 6,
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
