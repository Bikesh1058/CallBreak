import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engine/game_engine.dart';
import '../widgets/card_back_widget.dart';
import '../widgets/player_badge.dart';
import '../widgets/playing_card_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final CallBreakEngine engine = CallBreakEngine();
  late final AnimationController _shuffleController;
  bool _forceLandscape = false;

  @override
  void initState() {
    super.initState();
    _shuffleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 540),
    )..repeat(reverse: true);
    engine.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (!mounted) return;
    if (engine.phase == GamePhase.shuffling) {
      if (!_shuffleController.isAnimating) {
        _shuffleController.repeat(reverse: true);
      }
    } else if (_shuffleController.isAnimating) {
      _shuffleController.stop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    engine.removeListener(_onStateChanged);
    _shuffleController.dispose();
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
          runSpacing: 12,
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
          style: TextStyle(
            color: Color(0xFFFFD54F),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360, maxHeight: 320),
          child: SingleChildScrollView(
            child: Table(
              border: TableBorder.all(color: Colors.white12),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFF144533)),
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Rd',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...engine.players.map(
                      (p) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p.name,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                for (int r = 0;
                    r < engine.players.first.roundScores.length;
                    r++)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          '${r + 1}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                      ...engine.players.map(
                        (p) => Padding(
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
                        ),
                      ),
                    ],
                  ),
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFF081F16)),
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'Tot',
                        style: TextStyle(
                          color: Color(0xFFFFD54F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...engine.players.map(
                      (p) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p.totalScore.toStringAsFixed(1),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFFFFD54F)),
            ),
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = constraints.maxWidth > constraints.maxHeight;
              return isLandscape
                  ? _buildLandscapeLayout(constraints)
                  : _buildPortraitLayout(constraints);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar({bool compact = false}) {
    final iconSize = compact ? 19.0 : 21.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: compact ? 2 : 4),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Color(0xFFFFE082),
              size: 18,
            ),
            onPressed: () => Navigator.maybePop(context),
          ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                'Rd ${engine.currentRound}/${CallBreakEngine.totalRounds} • ♠ Trump',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFFFFE082),
                  fontWeight: FontWeight.w600,
                  fontSize: compact ? 11 : 12,
                ),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Emotes',
            icon: Icon(
              Icons.emoji_emotions_outlined,
              color: const Color(0xFFFFE082),
              size: iconSize,
            ),
            onPressed: _showEmotes,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Rotate / Lock Orientation',
            icon: Icon(
              Icons.screen_rotation,
              color: const Color(0xFFFFE082),
              size: iconSize,
            ),
            onPressed: _toggleOrientation,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Scoreboard',
            icon: Icon(
              Icons.leaderboard_rounded,
              color: const Color(0xFFFFE082),
              size: iconSize,
            ),
            onPressed: _showScoreboard,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Restart Match',
            icon: Icon(
              Icons.refresh_rounded,
              color: const Color(0xFFFFE082),
              size: iconSize,
            ),
            onPressed: engine.startNewMatch,
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(BoxConstraints constraints) {
    final compactSide = constraints.maxWidth < 400;
    return Column(
      children: [
        _buildTopBar(compact: constraints.maxHeight < 660),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlayerBadge(
              player: engine.players[2],
              isActiveTurn: engine.currentTurnIndex == 2 &&
                  engine.phase == GamePhase.playing,
              compact: compactSide,
            ),
            const SizedBox(height: 4),
            _buildOpponentHand(
              count: engine.players[2].hand.length,
              vertical: false,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            engine.statusBanner,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PlayerBadge(
                      player: engine.players[3],
                      isActiveTurn: engine.currentTurnIndex == 3 &&
                          engine.phase == GamePhase.playing,
                      compact: true,
                    ),
                    const SizedBox(height: 6),
                    _buildOpponentHand(
                      count: engine.players[3].hand.length,
                      vertical: true,
                      compact: true,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RepaintBoundary(
                  child: _buildCenterTableArea(isLandscape: false),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PlayerBadge(
                      player: engine.players[1],
                      isActiveTurn: engine.currentTurnIndex == 1 &&
                          engine.phase == GamePhase.playing,
                      compact: true,
                    ),
                    const SizedBox(height: 6),
                    _buildOpponentHand(
                      count: engine.players[1].hand.length,
                      vertical: true,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _buildPhaseActionBar(compact: constraints.maxHeight < 680),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PlayerBadge(
                player: engine.players[0],
                isActiveTurn: engine.currentTurnIndex == 0 &&
                    engine.phase == GamePhase.playing,
                compact: compactSide,
              ),
              if (engine.activeEmote != null) ...[
                const SizedBox(width: 8),
                Text(engine.activeEmote!, style: const TextStyle(fontSize: 26)),
              ],
            ],
          ),
        ),
        RepaintBoundary(
          child: _buildHumanHand(
            isLandscape: false,
            screenSize: constraints.biggest,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildLandscapeLayout(BoxConstraints constraints) {
    final sidebarWidth = (constraints.maxWidth * 0.19).clamp(120.0, 168.0);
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerBadge(
                            player: engine.players[2],
                            isActiveTurn: engine.currentTurnIndex == 2 &&
                                engine.phase == GamePhase.playing,
                            compact: true,
                          ),
                          const SizedBox(width: 8),
                          _buildOpponentHand(
                            count: engine.players[2].hand.length,
                            vertical: false,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 8,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerBadge(
                            player: engine.players[3],
                            isActiveTurn: engine.currentTurnIndex == 3 &&
                                engine.phase == GamePhase.playing,
                            compact: true,
                          ),
                          const SizedBox(height: 4),
                          _buildOpponentHand(
                            count: engine.players[3].hand.length,
                            vertical: false,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 8,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerBadge(
                            player: engine.players[1],
                            isActiveTurn: engine.currentTurnIndex == 1 &&
                                engine.phase == GamePhase.playing,
                            compact: true,
                          ),
                          const SizedBox(height: 4),
                          _buildOpponentHand(
                            count: engine.players[1].hand.length,
                            vertical: false,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                    RepaintBoundary(
                      child: _buildCenterTableArea(isLandscape: true),
                    ),
                  ],
                ),
              ),
              _buildPhaseActionBar(compact: true),
              RepaintBoundary(
                child: _buildHumanHand(
                  isLandscape: true,
                  screenSize: constraints.biggest,
                ),
              ),
              const SizedBox(height: 2),
            ],
          ),
        ),
        Container(
          width: sidebarWidth,
          padding: const EdgeInsets.all(8),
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
                Text(engine.activeEmote!, style: const TextStyle(fontSize: 28)),
              Text(
                engine.statusBanner,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontSize: 11.5,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E43),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ),
                  onPressed: _showScoreboard,
                  icon: const Icon(Icons.leaderboard, size: 15),
                  label: const Text('Scores', style: TextStyle(fontSize: 11.5)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Renders an opponent's visible fanned card backs reflecting remaining cards.
  Widget _buildOpponentHand({
    required int count,
    required bool vertical,
    required bool compact,
  }) {
    if (count <= 0) {
      return SizedBox(width: vertical ? 26 : 60, height: vertical ? 48 : 26);
    }

    final visibleCount = math.min(count, 13);
    final cardW = compact ? 18.0 : 22.0;
    final cardH = cardW * 1.44;
    final step = compact ? 5.5 : 7.0;

    if (vertical) {
      final totalH = cardH + (visibleCount - 1) * step;
      return SizedBox(
        width: cardW + 4,
        height: totalH,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (int i = 0; i < visibleCount; i++)
              Positioned(
                top: i * step,
                child: CardBackWidget(width: cardW, height: cardH),
              ),
          ],
        ),
      );
    }

    final totalW = cardW + (visibleCount - 1) * step;
    return SizedBox(
      width: totalW,
      height: cardH + 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (int i = 0; i < visibleCount; i++)
            Positioned(
              left: i * step,
              child: CardBackWidget(width: cardW, height: cardH),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterTableArea({required bool isLandscape}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availW =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 200.0;
        final availH =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 160.0;
        final base = math.min(availW, availH);

        final cardW = (base * (isLandscape ? 0.30 : 0.32)).clamp(42.0, 66.0);
        final cardH = cardW * 1.44;
        final offset = (base * 0.22).clamp(24.0, 48.0);

        return Center(
          child: SizedBox(
            width: math.min(availW, offset * 2 + cardW + 24),
            height: math.min(availH, offset * 1.6 + cardH + 24),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Table center felt emblem ring
                Container(
                  width: (base * 0.72).clamp(96.0, 168.0),
                  height: (base * 0.54).clamp(72.0, 128.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(70),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.28),
                      width: 1.5,
                    ),
                  ),
                ),

                // 1) Riffle-shuffle animation before every round
                if (engine.phase == GamePhase.shuffling)
                  _buildShuffleDeckAnimation(cardW, cardH),

                // 2) Card-by-card dealing animation from center deck
                if (engine.phase == GamePhase.dealing)
                  _buildDealingDeckAnimation(cardW, cardH, offset),

                // 3) Played trick cards with flight-in and winner sweep
                for (final played in engine.currentTrick)
                  _buildAnimatedTrickCard(
                    played: played,
                    cardW: cardW,
                    cardH: cardH,
                    offset: offset,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShuffleDeckAnimation(double cardW, double cardH) {
    return AnimatedBuilder(
      animation: _shuffleController,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_shuffleController.value);
        final split = t * (cardW * 0.65);
        final tilt = t * 0.14;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(-split, -t * 4),
              child: Transform.rotate(
                angle: -tilt,
                child:
                    CardBackWidget(width: cardW * 0.85, height: cardH * 0.85),
              ),
            ),
            Transform.translate(
              offset: Offset(split, t * 4),
              child: Transform.rotate(
                angle: tilt,
                child:
                    CardBackWidget(width: cardW * 0.85, height: cardH * 0.85),
              ),
            ),
            Transform.translate(
              offset: Offset(0, -split * 0.12),
              child: CardBackWidget(width: cardW * 0.85, height: cardH * 0.85),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDealingDeckAnimation(
    double cardW,
    double cardH,
    double offset,
  ) {
    final target = engine.dealingTargetPlayer ?? 0;
    final targetOffset = _trickOffset(target, offset * 1.55);

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (engine.cardsRemainingInDeck > 1)
          Transform.translate(
            offset: const Offset(-2, 2),
            child: CardBackWidget(width: cardW * 0.8, height: cardH * 0.8),
          ),
        if (engine.cardsRemainingInDeck > 0)
          CardBackWidget(width: cardW * 0.8, height: cardH * 0.8),
        TweenAnimationBuilder<Offset>(
          key: ValueKey('deal_${engine.cardsRemainingInDeck}_$target'),
          tween: Tween(begin: Offset.zero, end: targetOffset),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          builder: (context, pos, child) {
            return Transform.translate(offset: pos, child: child);
          },
          child: CardBackWidget(width: cardW * 0.74, height: cardH * 0.74),
        ),
      ],
    );
  }

  Widget _buildAnimatedTrickCard({
    required PlayedCard played,
    required double cardW,
    required double cardH,
    required double offset,
  }) {
    final isSweeping = engine.sweepingToPlayer != null;
    final restOffset = _trickOffset(played.playerIndex, offset);
    final startOffset = _trickOffset(played.playerIndex, offset * 2.1);
    final sweepOffset = isSweeping
        ? _trickOffset(engine.sweepingToPlayer!, offset * 2.4)
        : restOffset;
    final subtleAngle = (played.playerIndex - 1.5) * 0.04;

    return TweenAnimationBuilder<Offset>(
      key: ValueKey(
        'trick_${engine.currentRound}_${played.playerIndex}_${played.card.id}',
      ),
      tween: Tween(begin: startOffset, end: restOffset),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, entryOffset, child) {
        final target = isSweeping ? sweepOffset : entryOffset;
        return AnimatedContainer(
          duration: Duration(milliseconds: isSweeping ? 320 : 120),
          curve: Curves.easeInCubic,
          transform: Matrix4.translationValues(target.dx, target.dy, 0)
            ..rotateZ(subtleAngle),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 280),
            opacity: isSweeping ? 0.0 : 1.0,
            child: child,
          ),
        );
      },
      child: PlayingCardWidget(
        card: played.card,
        width: cardW,
        height: cardH,
        isPlayable: true,
      ),
    );
  }

  Offset _trickOffset(int playerIndex, double d) {
    switch (playerIndex) {
      case 0:
        return Offset(0, d * 0.7);
      case 1:
        return Offset(d * 0.95, 0);
      case 2:
        return Offset(0, -d * 0.7);
      default:
        return Offset(-d * 0.95, 0);
    }
  }

  Widget _buildPhaseActionBar({bool compact = false}) {
    if (engine.phase == GamePhase.bidding && engine.currentTurnIndex == 0) {
      final btnSize = compact ? 32.0 : 36.0;
      return Container(
        margin: EdgeInsets.symmetric(vertical: compact ? 3 : 5, horizontal: 10),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0A241A).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD4AF37)),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          runSpacing: 5,
          children: [
            Text(
              'Your Bid:',
              style: TextStyle(
                color: const Color(0xFFFFD54F),
                fontWeight: FontWeight.bold,
                fontSize: compact ? 12 : 13,
              ),
            ),
            for (int b = 1; b <= 8; b++)
              SizedBox(
                width: btnSize,
                height: btnSize,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: const Color(0xFF1B5E43),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    engine.submitBid(0, b);
                  },
                  child: Text(
                    '$b',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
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
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 6),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 18 : 24,
              vertical: compact ? 8 : 11,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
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

  /// Realistic curved fan hand for the human player.
  Widget _buildHumanHand({
    required bool isLandscape,
    required Size screenSize,
  }) {
    final hand = engine.players[0].hand;
    final cardH = isLandscape
        ? (screenSize.height * 0.22).clamp(62.0, 90.0)
        : (screenSize.height * 0.125).clamp(72.0, 104.0);
    final cardW = cardH / 1.46;

    if (hand.isEmpty) return SizedBox(height: cardH + 16);

    final isMyTurn =
        engine.phase == GamePhase.playing && engine.currentTurnIndex == 0;
    final validCards = engine.humanValidCards;
    final lift = isLandscape ? 8.0 : 12.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = math.max(cardW, constraints.maxWidth - 20);
        final overlap = hand.length > 1
            ? math.min(cardW * 0.62, (maxW - cardW) / (hand.length - 1))
            : 0.0;
        final totalWidth = cardW + overlap * (hand.length - 1);
        final mid = (hand.length - 1) / 2.0;

        return SizedBox(
          height: cardH + lift + 10,
          child: Center(
            child: SizedBox(
              width: totalWidth,
              height: cardH + lift + 10,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (int i = 0; i < hand.length; i++)
                    Builder(
                      builder: (context) {
                        final norm =
                            mid == 0 ? 0.0 : (i - mid) / math.max(mid, 1.0);
                        final angle = norm * (isLandscape ? 0.09 : 0.13);
                        final archDrop =
                            (norm * norm) * (isLandscape ? 5.0 : 9.0);
                        final isPlayableCard =
                            isMyTurn && validCards.contains(hand[i]);

                        return AnimatedPositioned(
                          duration: const Duration(milliseconds: 170),
                          curve: Curves.easeOut,
                          left: i * overlap,
                          top: (isPlayableCard ? 0 : lift) + archDrop,
                          child: Transform.rotate(
                            angle: angle,
                            alignment: Alignment.bottomCenter,
                            child: PlayingCardWidget(
                              card: hand[i],
                              width: cardW,
                              height: cardH,
                              isPlayable: !isMyTurn || isPlayableCard,
                              onTap: isPlayableCard
                                  ? () => engine.playCard(0, hand[i])
                                  : null,
                            ),
                          ),
                        );
                      },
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
