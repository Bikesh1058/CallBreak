import 'package:flutter/material.dart';
import '../models/player_model.dart';

class PlayerBadge extends StatelessWidget {
  final Player player;
  final bool isActiveTurn;
  final bool compact;

  const PlayerBadge({
    super.key,
    required this.player,
    required this.isActiveTurn,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0A261C).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActiveTurn
              ? const Color(0xFFFFD54F)
              : const Color(0xFFD4AF37).withValues(alpha: 0.35),
          width: isActiveTurn ? 2.2 : 1.0,
        ),
        boxShadow: isActiveTurn
            ? [
                BoxShadow(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                  blurRadius: 12,
                )
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: compact ? 14 : 17,
            backgroundColor: isActiveTurn
                ? const Color(0xFFD4AF37)
                : const Color(0xFF1B5E43),
            child: Text(
              player.name[0].toUpperCase(),
              style: TextStyle(
                color: isActiveTurn ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: compact ? 13 : 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                player.name,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 12 : 13,
                ),
              ),
              Text(
                'Bid: ${player.tricksWon}/${player.bid == 0 ? "-" : player.bid}  •  ${player.totalScore.toStringAsFixed(1)}',
                style: TextStyle(
                  color: const Color(0xFFE6C875),
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
