import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engine/game_engine.dart';
import '../models/card_model.dart';
import '../widgets/playing_card_widget.dart';
import '../widgets/player_badge.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final CallBreakEngine engine = CallBreakEngine();
  bool _forceLandscape = false;

  @override
  void initState() {
    super.initState();
    engine.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    engine.removeListener(_onStateChanged);
    engine.dispose();
    super.dispose();
  }

  void _toggleOrientation() {
    setState(() => _forceLandscape = !_forceLandscape);
    if (_forceLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  void _showEmotes() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A241A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 16,
          children: ['😎', '🔥', '👏', '😂', '😮', '♠️']
              .map(
                (e) => GestureDetector(
                  onTap: () {
                    engine.triggerEmote(e);
                    Navigator.pop(context);
                  },
                  child: Text(e, style: const TextStyle(fontSize: 34)),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showScoreboard() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D2E22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
        ),
        title: const Text(
          'Live Scoreboard',
          style:
              TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 320,
          child: Table(
            border: TableBorder.all(color: Colors.white12),
            children: [
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFF144533)),
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Rd',
                        style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold)),
                  ),
                  ...engine.players.map((p) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      )),
                ],
              ),
              for (int r = 0; r < engine.players.first.roundScores.length; r++)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('${r + 1}',
                          style: const TextStyle(color: Colors.white70)),
                    ),
                    ...engine.players.map((p) => Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            p.roundScores[r].toStringAsFixed(1),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.roundScores[r] >= 0
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),
                        )),
                  ],
                ),
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFF081F16)),
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Tot',
                        style: TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.bold)),
                  ),
                  ...engine.players.map((p) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p.totalScore.toStringAsFixed(1),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Color(0xFFFFD54F),
                              fontWeight: FontWeight.bold),
                        ),
                      )),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Close', style: TextStyle(color: Color(0xFFFFD54F))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.05,
            colors: [
              Color(0xFF145C42),
              Color(0xFF0B3526),
              Color(0xFF061B13),
            ],
          ),
        ),
        child: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              return orientation == Orientation.landscape
                  ? _buildLandscapeLayout()
                  : _buildPortraitLayout();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar({bool compact = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 2 : 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Color(0xFFFFE082), size: 18),
                onPressed: () => Navigator.maybePop(context),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.45)),
                ),
                child: Text(
                  'Round ${engine.currentRound}/${CallBreakEngine.totalRounds}  •  ♠ Trump',
                  style: const TextStyle(
                    color: Color(0xFFFFE082),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Emotes',
                icon: const Icon(Icons.emoji_emotions_outlined,
                    color: Color(0xFFFFE082), size: 22),
                onPressed: _showEmotes,
              ),
              IconButton(
                tooltip: 'Rotate / Lock Orientation',
                icon: const Icon(Icons.screen_rotation,
                    color: Color(0xFFFFE082), size: 22),
                onPressed: _toggleOrientation,
              ),
              IconButton(
                tooltip: 'Scoreboard',
                icon: const Icon(Icons.leaderboard_rounded,
                    color: Color(0xFFFFE082), size: 22),
                onPressed: _showScoreboard,
              ),
              IconButton(
                tooltip: 'Restart Match',
                icon: const Icon(Icons.refresh_rounded,
                    color: Color(0xFFFFE082), size: 22),
                onPressed: engine.startNewMatch,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        _buildTopBar(),
        PlayerBadge(
          player: engine.players[2],
          isActiveTurn:
              engine.currentTurnIndex == 2 && engine.phase == GamePhase.playing,
        ),
        const SizedBox(height: 6),
        Text(
          engine.statusBanner,
          style: const TextStyle(
              color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
        ),
        Expanded(
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: PlayerBadge(
                  player: engine.players[3],
                  isActiveTurn: engine.currentTurnIndex == 3 &&
                      engine.phase == GamePhase.playing,
                  compact: true,
                ),
              ),
              Expanded(child: _buildCenterTrickArea(isLandscape: false)),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: PlayerBadge(
                  player: engine.players[1],
                  isActiveTurn: engine.currentTurnIndex == 1 &&
                      engine.phase == GamePhase.playing,
                  compact: true,
                ),
              ),
            ],
          ),
        ),
        _buildPhaseActionBar(),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PlayerBadge(
                player: engine.players[0],
                isActiveTurn: engine.currentTurnIndex == 0 &&
                    engine.phase == GamePhase.playing,
              ),
              if (engine.activeEmote != null) ...[
                const SizedBox(width: 10),
                Text(engine.activeEmote!, style: const TextStyle(fontSize: 28)),
              ],
            ],
          ),
        ),
        _buildHumanHand(isLandscape: false),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _buildTopBar(compact: true),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 0,
                      child: PlayerBadge(
                        player: engine.players[2],
                        isActiveTurn: engine.currentTurnIndex == 2 &&
                            engine.phase == GamePhase.playing,
                        compact: true,
                      ),
                    ),
                    Positioned(
                      left: 14,
                      child: PlayerBadge(
                        player: engine.players[3],
                        isActiveTurn: engine.currentTurnIndex == 3 &&
                            engine.phase == GamePhase.playing,
                        compact: true,
                      ),
                    ),
                    Positioned(
                      right: 14,
                      child: PlayerBadge(
                        player: engine.players[1],
                        isActiveTurn: engine.currentTurnIndex == 1 &&
                            engine.phase == GamePhase.playing,
                        compact: true,
                      ),
                    ),
                    _buildCenterTrickArea(isLandscape: true),
                  ],
                ),
              ),
              _buildPhaseActionBar(),
              _buildHumanHand(isLandscape: true),
              const SizedBox(height: 4),
            ],
          ),
        ),
        Container(
          width: 148,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            border: const Border(left: BorderSide(color: Colors.white12)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PlayerBadge(
                player: engine.players[0],
                isActiveTurn: engine.currentTurnIndex == 0 &&
                    engine.phase == GamePhase.playing,
                compact: true,
              ),
              if (engine.activeEmote != null)
                Text(engine.activeEmote!, style: const TextStyle(fontSize: 32)),
              Text(
                engine.statusBanner,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFFE082), fontSize: 12),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E43),
                  foregroundColor: Colors.white,
                ),
                onPressed: _showScoreboard,
                icon: const Icon(Icons.leaderboard, size: 16),
                label: const Text('Scores', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCenterTrickArea({required bool isLandscape}) {
    final cardW = isLandscape ? 54.0 : 60.0;
    final cardH = isLandscape ? 78.0 : 88.0;
    final offset = isLandscape ? 36.0 : 42.0;

    return SizedBox(
      width: 210,
      height: isLandscape ? 160 : 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: isLandscape ? 140 : 155,
            height: isLandscape ? 105 : 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(70),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.28),
                width: 1.5,
              ),
            ),
          ),
          for (final played in engine.currentTrick)
            AnimatedSlide(
              duration: const Duration(milliseconds: 220),
              offset: Offset.zero,
              child: Transform.translate(
                offset: _trickOffset(played.playerIndex, offset),
                child: PlayingCardWidget(
                  card: played.card,
                  width: cardW,
                  height: cardH,
                  isPlayable: true,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Offset _trickOffset(int playerIndex, double d) {
    switch (playerIndex) {
      case 0:
        return Offset(0, d * 0.75);
      case 1:
        return Offset(d * 1.0, 0);
      case 2:
        return Offset(0, -d * 0.75);
      default:
        return Offset(-d * 1.0, 0);
    }
  }

  Widget _buildPhaseActionBar() {
    if (engine.phase == GamePhase.bidding && engine.currentTurnIndex == 0) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A241A).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD4AF37)),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            const Text(
              'Your Bid:',
              style: TextStyle(
                  color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
            ),
            for (int b = 1; b <= 8; b++)
              SizedBox(
                width: 36,
                height: 36,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: const Color(0xFF1B5E43),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    engine.submitBid(0, b);
                  },
                  child: Text('$b',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      );
    }

    if (engine.phase == GamePhase.roundOver ||
        engine.phase == GamePhase.matchOver) {
      final isMatchOver = engine.phase == GamePhase.matchOver;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          onPressed: isMatchOver ? engine.startNewMatch : engine.nextRound,
          icon: Icon(isMatchOver ? Icons.replay : Icons.arrow_forward),
          label: Text(
            isMatchOver
                ? 'Play New Match'
                : 'Start Round ${engine.currentRound + 1}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildHumanHand({required bool isLandscape}) {
    final hand = engine.players[0].hand;
    if (hand.isEmpty) return const SizedBox(height: 80);

    final isMyTurn =
        engine.phase == GamePhase.playing && engine.currentTurnIndex == 0;
    final validCards = isMyTurn ? engine.getValidCards(0) : <PlayingCard>[];

    final cardW = isLandscape ? 58.0 : 62.0;
    final cardH = isLandscape ? 84.0 : 92.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth - 20;
        final overlap = hand.length > 1
            ? math.min(cardW * 0.65, (maxW - cardW) / (hand.length - 1))
            : 0.0;
        final totalWidth = cardW + overlap * (hand.length - 1);

        return SizedBox(
          height: cardH + 18,
          child: Center(
            child: SizedBox(
              width: totalWidth,
              height: cardH + 18,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (int i = 0; i < hand.length; i++)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      left: i * overlap,
                      top: isMyTurn && validCards.contains(hand[i]) ? 0 : 12,
                      child: PlayingCardWidget(
                        card: hand[i],
                        width: cardW,
                        height: cardH,
                        isPlayable: !isMyTurn || validCards.contains(hand[i]),
                        onTap: isMyTurn && validCards.contains(hand[i])
                            ? () => engine.playCard(0, hand[i])
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
