import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/card_model.dart';

/// Authentic matte linen-finish playing card with real multi-pip layouts (2–10),
/// refined court cards (J/Q/K), crowned Ace of Spades, and paper-thin edges.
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

  bool get _isCourt => card.rank >= 11 && card.rank <= 13;
  bool get _isAce => card.rank == 14;

  String get _courtEmblem {
    switch (card.rank) {
      case 13:
        return '♔';
      case 12:
        return '♕';
      default:
        return '♞';
    }
  }

  @override
  Widget build(BuildContext context) {
    final inkColor =
        card.isRed ? const Color(0xFFB71C24) : const Color(0xFF181A20);
    const antiqueGold = Color(0xFFB08D3C);
    final radius = (width * 0.085).clamp(4.0, 7.5);
    final cornerInset = (width * 0.065).clamp(2.5, 5.0);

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
            color: const Color(0xFFFAF8F3),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: const Color(0xFFCCC5B8),
              width: 0.7,
            ),
            boxShadow: [
              // Tight paper contact shadow
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 2.5,
                offset: const Offset(0, 1),
              ),
              // Soft diffused lift shadow
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: CustomPaint(
              painter: _LinenPaperPainter(),
              child: Stack(
                children: [
                  // Top-left index (rank + suit)
                  Positioned(
                    top: cornerInset,
                    left: cornerInset + 1,
                    child: _buildCornerIndex(inkColor),
                  ),

                  // Authentic center pip layout / court / Ace
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.21,
                        vertical: height * 0.14,
                      ),
                      child: _buildCenterFace(inkColor, antiqueGold),
                    ),
                  ),

                  // Bottom-right inverted index
                  Positioned(
                    bottom: cornerInset,
                    right: cornerInset + 1,
                    child: Transform.rotate(
                      angle: math.pi,
                      child: _buildCornerIndex(inkColor),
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

  Widget _buildCornerIndex(Color inkColor) {
    final isTen = card.rank == 10;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          card.rankLabel,
          style: TextStyle(
            color: inkColor,
            fontSize: width * (isTen ? 0.165 : 0.20),
            fontWeight: FontWeight.w800,
            letterSpacing: isTen ? -1.1 : -0.6,
            height: 0.95,
          ),
        ),
        Text(
          card.suitSymbol,
          style: TextStyle(
            color: inkColor,
            fontSize: width * 0.16,
            height: 0.95,
          ),
        ),
      ],
    );
  }

  Widget _buildCenterFace(Color inkColor, Color antiqueGold) {
    if (_isAce) {
      final isSpades = card.suit == Suit.spades;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSpades)
              Text(
                '♛',
                style: TextStyle(
                  color: antiqueGold,
                  fontSize: width * 0.18,
                  height: 0.85,
                ),
              ),
            Text(
              card.suitSymbol,
              style: TextStyle(
                color: inkColor,
                fontSize: width * (isSpades ? 0.44 : 0.42),
                height: 1.0,
              ),
            ),
          ],
        ),
      );
    }

    if (_isCourt) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF3EFE6),
          borderRadius: BorderRadius.circular(2.5),
          border: Border.all(
            color: antiqueGold.withValues(alpha: 0.65),
            width: 0.75,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: inkColor.withValues(alpha: 0.16),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _courtEmblem,
                  style: TextStyle(
                    color: antiqueGold,
                    fontSize: width * 0.24,
                    height: 1.0,
                  ),
                ),
                Text(
                  card.suitSymbol,
                  style: TextStyle(
                    color: inkColor,
                    fontSize: width * 0.22,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Authentic symmetrical playing-card pip positions (normalized -1..1)
    final positions = _pipPositions(card.rank);
    final pipSize = width * (card.rank >= 8 ? 0.18 : 0.21);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final p in positions)
              Positioned(
                left: (p.dx * 0.5 + 0.5) * w - pipSize * 0.5,
                top: (p.dy * 0.5 + 0.5) * h - pipSize * 0.5,
                child: Transform.rotate(
                  angle: p.dy > 0.15 ? math.pi : 0.0,
                  child: SizedBox(
                    width: pipSize,
                    height: pipSize,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Text(
                        card.suitSymbol,
                        style: TextStyle(color: inkColor, height: 1.0),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Traditional Bicycle-style pip coordinates in [-1, 1] x [-1, 1].
  List<Offset> _pipPositions(int rank) {
    switch (rank) {
      case 2:
        return const [Offset(0, -0.78), Offset(0, 0.78)];
      case 3:
        return const [Offset(0, -0.82), Offset(0, 0), Offset(0, 0.82)];
      case 4:
        return const [
          Offset(-0.62, -0.78),
          Offset(0.62, -0.78),
          Offset(-0.62, 0.78),
          Offset(0.62, 0.78),
        ];
      case 5:
        return const [
          Offset(-0.62, -0.78),
          Offset(0.62, -0.78),
          Offset(0, 0),
          Offset(-0.62, 0.78),
          Offset(0.62, 0.78),
        ];
      case 6:
        return const [
          Offset(-0.62, -0.82),
          Offset(0.62, -0.82),
          Offset(-0.62, 0),
          Offset(0.62, 0),
          Offset(-0.62, 0.82),
          Offset(0.62, 0.82),
        ];
      case 7:
        return const [
          Offset(-0.62, -0.82),
          Offset(0.62, -0.82),
          Offset(0, -0.42),
          Offset(-0.62, 0),
          Offset(0.62, 0),
          Offset(-0.62, 0.82),
          Offset(0.62, 0.82),
        ];
      case 8:
        return const [
          Offset(-0.62, -0.82),
          Offset(0.62, -0.82),
          Offset(0, -0.42),
          Offset(-0.62, 0),
          Offset(0.62, 0),
          Offset(0, 0.42),
          Offset(-0.62, 0.82),
          Offset(0.62, 0.82),
        ];
      case 9:
        return const [
          Offset(-0.64, -0.85),
          Offset(0.64, -0.85),
          Offset(-0.64, -0.28),
          Offset(0.64, -0.28),
          Offset(0, 0),
          Offset(-0.64, 0.28),
          Offset(0.64, 0.28),
          Offset(-0.64, 0.85),
          Offset(0.64, 0.85),
        ];
      case 10:
      default:
        return const [
          Offset(-0.64, -0.85),
          Offset(0.64, -0.85),
          Offset(0, -0.55),
          Offset(-0.64, -0.28),
          Offset(0.64, -0.28),
          Offset(-0.64, 0.28),
          Offset(0.64, 0.28),
          Offset(0, 0.55),
          Offset(-0.64, 0.85),
          Offset(0.64, 0.85),
        ];
    }
  }
}

/// Ultra-subtle air-cushion linen weave texture for matte cardstock feel.
class _LinenPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grain = Paint()
      ..color = const Color(0xFF8A7F6E).withValues(alpha: 0.035)
      ..strokeWidth = 0.5;

    const step = 4.0;
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grain);
    }
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grain);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
