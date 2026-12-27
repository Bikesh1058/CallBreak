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
      duration: const Duration(milliseconds: 220),
      constraints: BoxConstraints(maxWidth: compact ? 132 : 190),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0A261C).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActiveTurn
              ? const Color(0xFFFFD54F)
              : const Color(0xFFD4AF37).withValues(alpha: 0.35),
          width: isActiveTurn ? 2.0 : 1.0,
        ),
        boxShadow: isActiveTurn
            ? [
                BoxShadow(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: compact ? 12 : 16,
            backgroundColor: isActiveTurn
                ? const Color(0xFFD4AF37)
                : const Color(0xFF1B5E43),
            child: Text(
              player.name[0].toUpperCase(),
              style: TextStyle(
                color: isActiveTurn ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: compact ? 12 : 14,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 11 : 13,
                  ),
                ),
                Text(
                  '${player.tricksWon}/${player.bid == 0 ? "-" : player.bid} • ${player.totalScore.toStringAsFixed(1)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFFE6C875),
                    fontSize: compact ? 9.5 : 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
