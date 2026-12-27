import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/card_model.dart';
import '../models/player_model.dart';

enum GamePhase { shuffling, dealing, bidding, playing, roundOver, matchOver }

class PlayedCard {
  final int playerIndex;
  final PlayingCard card;

  const PlayedCard({required this.playerIndex, required this.card});
}

class CallBreakEngine extends ChangeNotifier {
  static const int totalRounds = 5;

  final List<Player> players = [
    Player(index: 0, name: 'You', isHuman: true, seatLabel: 'South'),
    Player(index: 1, name: 'Rohan', isHuman: false, seatLabel: 'East'),
    Player(index: 2, name: 'Amit', isHuman: false, seatLabel: 'North'),
    Player(index: 3, name: 'Sarah', isHuman: false, seatLabel: 'West'),
  ];

  int currentRound = 1;
  int dealerIndex = 0;
  int currentTurnIndex = 0;
  GamePhase phase = GamePhase.shuffling;

  final List<PlayedCard> currentTrick = [];
  final Set<PlayingCard> _playedCardsThisRound = {};
  final List<Set<Suit>> _voidSuitsByPlayer = List.generate(4, (_) => <Suit>{});
  int? lastTrickWinner;
  int? sweepingToPlayer;
  int? dealingTargetPlayer;
  int cardsRemainingInDeck = 52;
  String statusBanner = 'Shuffling deck...';
  String? activeEmote;

  bool _isBusy = false;
  bool _isDisposed = false;
  int _sessionToken = 0;
  Timer? _turnTimer;
  Timer? _trickTimer;
  Timer? _sweepTimer;
  Timer? _dealTimer;
  Timer? _emoteTimer;

  Set<PlayingCard> _cachedHumanValidCards = const {};

  CallBreakEngine() {
    startNewMatch();
  }

  /// Cached O(1) lookup set of legal cards for the human player on their turn.
  Set<PlayingCard> get humanValidCards => _cachedHumanValidCards;

  /// Smart bid recommendation for the human player based on their current hand.
  int get recommendedHumanBid {
    if (players[0].hand.isEmpty) return 1;
    return _estimateBotBid(players[0].hand);
  }

  void _cancelTimers() {
    _turnTimer?.cancel();
    _turnTimer = null;
    _trickTimer?.cancel();
    _trickTimer = null;
    _sweepTimer?.cancel();
    _sweepTimer = null;
    _dealTimer?.cancel();
    _dealTimer = null;
  }

  void _safeNotify() {
    if (_isDisposed) return;
    _refreshHumanValidCards();
    notifyListeners();
  }

  void _refreshHumanValidCards() {
    if (phase == GamePhase.playing && currentTurnIndex == 0 && !_isBusy) {
      _cachedHumanValidCards = getValidCards(0).toSet();
    } else {
      _cachedHumanValidCards = const {};
    }
  }

  void triggerEmote(String emote) {
    if (_isDisposed) return;
    _emoteTimer?.cancel();
    activeEmote = emote;
    notifyListeners();
    _emoteTimer = Timer(const Duration(seconds: 2), () {
      if (_isDisposed) return;
      if (activeEmote == emote) {
        activeEmote = null;
        notifyListeners();
      }
    });
  }

  void startNewMatch() {
    _sessionToken++;
    _cancelTimers();
    currentRound = 1;
    dealerIndex = 0;
    for (final p in players) {
      p.totalScore = 0.0;
      p.roundScores.clear();
    }
    _startRound();
  }

  void _startRound() {
    _sessionToken++;
    final token = _sessionToken;
    _cancelTimers();
    currentTrick.clear();
    _playedCardsThisRound.clear();
    for (final s in _voidSuitsByPlayer) {
      s.clear();
    }
    lastTrickWinner = null;
    sweepingToPlayer = null;
    dealingTargetPlayer = null;
    cardsRemainingInDeck = 52;
    _isBusy = false;

    for (final p in players) {
      p.hand = [];
      p.bid = 0;
      p.tricksWon = 0;
    }

    phase = GamePhase.shuffling;
    statusBanner = 'Round $currentRound/$totalRounds — Shuffling deck...';
    _safeNotify();

    final deck = _createShuffledDeck();

    // Choreographed 3-phase riffle shuffle (cut -> interleave -> square up)
    // before dealing cards out one by one.
    _dealTimer = Timer(const Duration(milliseconds: 1400), () {
      if (_isDisposed || token != _sessionToken) return;
      _beginDealing(deck, token);
    });
  }

  void _beginDealing(List<PlayingCard> deck, int token) {
    phase = GamePhase.dealing;
    statusBanner = 'Round $currentRound/$totalRounds — Dealing cards...';
    int cardIndex = 0;
    _safeNotify();

    _dealTimer = Timer.periodic(const Duration(milliseconds: 52), (timer) {
      if (_isDisposed || token != _sessionToken) {
        timer.cancel();
        return;
      }

      if (cardIndex >= deck.length) {
        timer.cancel();
        dealingTargetPlayer = null;
        cardsRemainingInDeck = 0;
        for (final p in players) {
          _sortHand(p.hand);
        }
        phase = GamePhase.bidding;
        currentTurnIndex = (dealerIndex + 1) % 4;
        statusBanner = 'Round $currentRound/$totalRounds — Place your bid';
        _safeNotify();

        if (!players[currentTurnIndex].isHuman) {
          _scheduleBotBid();
        }
        return;
      }

      final targetPlayer = (dealerIndex + 1 + cardIndex) % 4;
      dealingTargetPlayer = targetPlayer;
      players[targetPlayer].hand.add(deck[cardIndex]);
      if (targetPlayer == 0) {
        _sortHand(players[0].hand);
      }
      cardIndex++;
      cardsRemainingInDeck = deck.length - cardIndex;
      _safeNotify();
    });
  }

  List<PlayingCard> _createShuffledDeck() {
    final deck = <PlayingCard>[];
    for (final suit in Suit.values) {
      for (int rank = 2; rank <= 14; rank++) {
        deck.add(PlayingCard(suit: suit, rank: rank));
      }
    }
    deck.shuffle(Random());
    return deck;
  }

  void _sortHand(List<PlayingCard> hand) {
    const suitOrder = {
      Suit.spades: 0,
      Suit.hearts: 1,
      Suit.clubs: 2,
      Suit.diamonds: 3,
    };
    hand.sort((a, b) {
      final s = suitOrder[a.suit]!.compareTo(suitOrder[b.suit]!);
      if (s != 0) return s;
      return b.rank.compareTo(a.rank);
    });
  }

  void submitBid(int playerIndex, int bid) {
    if (_isDisposed ||
        phase != GamePhase.bidding ||
        playerIndex != currentTurnIndex) {
      return;
    }
    players[playerIndex].bid = bid.clamp(1, 8);
    statusBanner =
        '${players[playerIndex].name} bid ${players[playerIndex].bid}';

    final allBid = players.every((p) => p.bid > 0);
    if (allBid) {
      phase = GamePhase.playing;
      currentTurnIndex = (dealerIndex + 1) % 4;
      statusBanner = '${players[currentTurnIndex].name} leads the trick';
      _safeNotify();
      if (!players[currentTurnIndex].isHuman) {
        _scheduleBotPlay();
      }
    } else {
      currentTurnIndex = (currentTurnIndex + 1) % 4;
      _safeNotify();
      if (!players[currentTurnIndex].isHuman) {
        _scheduleBotBid();
      }
    }
  }

  void _scheduleBotBid() {
    final token = _sessionToken;
    _turnTimer?.cancel();
    _turnTimer = Timer(const Duration(milliseconds: 480), () {
      if (_isDisposed || token != _sessionToken || phase != GamePhase.bidding) {
        return;
      }
      final bot = players[currentTurnIndex];
      submitBid(bot.index, _estimateBotBid(bot.hand));
    });
  }

  int _estimateBotBid(List<PlayingCard> hand) {
    double tricks = 0.0;
    final bySuit = <Suit, List<PlayingCard>>{
      for (final s in Suit.values) s: [],
    };
    for (final c in hand) {
      bySuit[c.suit]!.add(c);
    }

    final spades = bySuit[Suit.spades]!;
    final spadeRanks = spades.map((c) => c.rank).toSet();
    if (spadeRanks.contains(14)) tricks += 1.0;
    if (spadeRanks.contains(13)) {
      tricks += spades.length >= 2 ? 0.95 : 0.55;
    }
    if (spadeRanks.contains(12)) {
      tricks += spades.length >= 3 ? 0.8 : 0.35;
    }
    if (spadeRanks.contains(11) && spades.length >= 4) {
      tricks += 0.6;
    }
    // Extra length in spades yields late-round trump tricks.
    if (spades.length >= 4) {
      tricks += (spades.length - 3) * 0.65;
    }

    for (final suit in Suit.values) {
      if (suit == Suit.spades) continue;
      final cards = bySuit[suit]!;
      final ranks = cards.map((c) => c.rank).toSet();
      if (ranks.contains(14)) {
        // Side-suit Ace is safer if the suit isn't too long (less chance of being trumped).
        tricks += cards.length <= 4 ? 0.92 : 0.7;
      }
      if (ranks.contains(13) && cards.length >= 2 && cards.length <= 4) {
        tricks += ranks.contains(14) ? 0.82 : 0.55;
      }
      if (ranks.contains(12) &&
          ranks.contains(14) &&
          ranks.contains(13) &&
          cards.length <= 4) {
        tricks += 0.5;
      }
      // Voids or singletons let a player trump opponents' high cards if holding spades.
      if (cards.isEmpty && spades.length >= 2) {
        tricks += 0.65;
      } else if (cards.length == 1 &&
          !ranks.contains(14) &&
          spades.length >= 3) {
        tricks += 0.35;
      }
    }

    return tricks.round().clamp(1, 8);
  }

  List<PlayingCard> getValidCards(int playerIndex) {
    final hand = players[playerIndex].hand;
    if (currentTrick.isEmpty) return List<PlayingCard>.from(hand);

    final ledSuit = currentTrick.first.card.suit;
    final currentWinning = _currentWinningPlay();
    final sameSuit = hand.where((c) => c.suit == ledSuit).toList();

    if (sameSuit.isNotEmpty) {
      if (currentWinning.card.suit == ledSuit) {
        final higher =
            sameSuit.where((c) => c.rank > currentWinning.card.rank).toList();
        if (higher.isNotEmpty) return higher;
      }
      return sameSuit;
    }

    final spades = hand.where((c) => c.suit == Suit.spades).toList();
    if (spades.isNotEmpty) {
      if (currentWinning.card.suit == Suit.spades) {
        final higherSpades =
            spades.where((c) => c.rank > currentWinning.card.rank).toList();
        if (higherSpades.isNotEmpty) return higherSpades;
      } else {
        return spades;
      }
    }

    return List<PlayingCard>.from(hand);
  }

  PlayedCard _currentWinningPlay() {
    PlayedCard best = currentTrick.first;
    for (final play in currentTrick.skip(1)) {
      if (_beats(play.card, best.card, currentTrick.first.card.suit)) {
        best = play;
      }
    }
    return best;
  }

  bool _beats(PlayingCard candidate, PlayingCard currentBest, Suit ledSuit) {
    if (candidate.suit == currentBest.suit) {
      return candidate.rank > currentBest.rank;
    }
    if (candidate.suit == Suit.spades && currentBest.suit != Suit.spades) {
      return true;
    }
    return false;
  }

  void playCard(int playerIndex, PlayingCard card) {
    if (_isDisposed ||
        phase != GamePhase.playing ||
        playerIndex != currentTurnIndex ||
        _isBusy) {
      return;
    }
    final valid =
        playerIndex == 0 ? _cachedHumanValidCards : getValidCards(playerIndex);
    if (!valid.contains(card)) return;

    if (currentTrick.isNotEmpty) {
      final ledSuit = currentTrick.first.card.suit;
      if (card.suit != ledSuit) {
        _voidSuitsByPlayer[playerIndex].add(ledSuit);
      }
    }

    players[playerIndex].hand.remove(card);
    _playedCardsThisRound.add(card);
    currentTrick.add(PlayedCard(playerIndex: playerIndex, card: card));

    if (currentTrick.length == 4) {
      _resolveTrick();
    } else {
      currentTurnIndex = (currentTurnIndex + 1) % 4;
      statusBanner = "${players[currentTurnIndex].name}'s turn";
      _safeNotify();
      if (!players[currentTurnIndex].isHuman) {
        _scheduleBotPlay();
      }
    }
  }

  /// Returns true if no unseen card of the same suit outranks [card].
  bool _isBossCard(PlayingCard card, List<PlayingCard> myHand) {
    for (int r = card.rank + 1; r <= 14; r++) {
      final higher = PlayingCard(suit: card.suit, rank: r);
      if (!_playedCardsThisRound.contains(higher) && !myHand.contains(higher)) {
        return false;
      }
    }
    return true;
  }

  /// Counts how many opponents are not yet known to be void in [suit].
  bool _anyOpponentVoidIn(int botIndex, Suit suit) {
    for (int i = 0; i < 4; i++) {
      if (i == botIndex) continue;
      if (_voidSuitsByPlayer[i].contains(suit)) return true;
    }
    return false;
  }

  PlayingCard _chooseBotLead(int botIndex, List<PlayingCard> valid) {
    final bot = players[botIndex];
    final needsTricks = bot.tricksWon < bot.bid;
    final nonSpades = valid.where((c) => c.suit != Suit.spades).toList();
    final spades = valid.where((c) => c.suit == Suit.spades).toList();

    if (needsTricks) {
      // 1) Cash an uncontested boss non-spade card when opponents aren't void.
      final safeBosses = nonSpades
          .where(
            (c) =>
                _isBossCard(c, valid) && !_anyOpponentVoidIn(botIndex, c.suit),
          )
          .toList();
      if (safeBosses.isNotEmpty) {
        safeBosses.sort((a, b) => b.rank.compareTo(a.rank));
        return safeBosses.first;
      }

      // 2) If holding strong/long spades, draw opponents' trumps with a boss spade.
      final bossSpades = spades.where((c) => _isBossCard(c, valid)).toList();
      if (bossSpades.isNotEmpty && spades.length >= 3) {
        bossSpades.sort((a, b) => b.rank.compareTo(a.rank));
        return bossSpades.first;
      }

      // 3) Bait / trap: lead a singleton or low card from a short side suit
      // to establish a trump void for the next time that suit is led.
      if (nonSpades.isNotEmpty && spades.isNotEmpty) {
        final counts = <Suit, int>{};
        for (final c in nonSpades) {
          counts[c.suit] = (counts[c.suit] ?? 0) + 1;
        }
        final trapCandidates = nonSpades.where((c) => c.rank <= 11).toList();
        if (trapCandidates.isNotEmpty) {
          trapCandidates.sort((a, b) {
            final lenCmp = counts[a.suit]!.compareTo(counts[b.suit]!);
            if (lenCmp != 0) return lenCmp;
            return a.rank.compareTo(b.rank);
          });
          return trapCandidates.first;
        }
      }
    } else {
      // Bid already met: duck with a safe low non-spade to avoid wasting trumps
      // or taking unnecessary overtricks.
      if (nonSpades.isNotEmpty) {
        nonSpades.sort((a, b) => a.rank.compareTo(b.rank));
        return nonSpades.first;
      }
    }

    // Fallback: lead lowest card (prefer non-spades).
    final pool = nonSpades.isNotEmpty ? nonSpades : valid;
    pool.sort((a, b) => a.rank.compareTo(b.rank));
    return pool.first;
  }

  PlayingCard _chooseBotFollow(int botIndex, List<PlayingCard> valid) {
    final bot = players[botIndex];
    final needsTricks = bot.tricksWon < bot.bid;
    final best = _currentWinningPlay();
    final ledSuit = currentTrick.first.card.suit;
    final isLastToPlay = currentTrick.length == 3;

    final winningCards =
        valid.where((c) => _beats(c, best.card, ledSuit)).toList();
    final losingCards =
        valid.where((c) => !_beats(c, best.card, ledSuit)).toList();

    if (winningCards.isNotEmpty) {
      winningCards.sort((a, b) => a.rank.compareTo(b.rank));

      // If bid is already met and we have a legal losing card, duck strategically.
      if (!needsTricks && losingCards.isNotEmpty) {
        losingCards.sort((a, b) => b.rank.compareTo(a.rank));
        return losingCards.first;
      }

      // 4th seat (last to play): always win as cheaply as possible.
      if (isLastToPlay) {
        return winningCards.first;
      }

      // 2nd/3rd seat: if we hold a boss card in the led suit, play it to secure
      // the trick; otherwise play the cheapest winning card to pressure next seats.
      final bossWinners =
          winningCards.where((c) => _isBossCard(c, bot.hand)).toList();
      if (bossWinners.isNotEmpty && bossWinners.first.suit != Suit.spades) {
        return bossWinners.first;
      }
      return winningCards.first;
    }

    // Cannot win the trick: discard smartly.
    // Prefer shedding a low card from a short non-spade suit to create a void.
    final nonSpades = valid.where((c) => c.suit != Suit.spades).toList();
    if (nonSpades.isNotEmpty) {
      final counts = <Suit, int>{};
      for (final c in bot.hand) {
        if (c.suit != Suit.spades) {
          counts[c.suit] = (counts[c.suit] ?? 0) + 1;
        }
      }
      nonSpades.sort((a, b) {
        // Don't throw away a boss Ace/King if avoidable.
        final aBoss = _isBossCard(a, bot.hand) ? 1 : 0;
        final bBoss = _isBossCard(b, bot.hand) ? 1 : 0;
        if (aBoss != bBoss) return aBoss.compareTo(bBoss);
        final lenCmp = (counts[a.suit] ?? 9).compareTo(counts[b.suit] ?? 9);
        if (lenCmp != 0) return lenCmp;
        return a.rank.compareTo(b.rank);
      });
      return nonSpades.first;
    }

    valid.sort((a, b) => a.rank.compareTo(b.rank));
    return valid.first;
  }

  void _scheduleBotPlay() {
    final token = _sessionToken;
    _turnTimer?.cancel();
    _turnTimer = Timer(const Duration(milliseconds: 520), () {
      if (_isDisposed ||
          token != _sessionToken ||
          phase != GamePhase.playing ||
          _isBusy) {
        return;
      }
      final botIndex = currentTurnIndex;
      final valid = getValidCards(botIndex);
      if (valid.isEmpty) return;

      final choice = currentTrick.isEmpty
          ? _chooseBotLead(botIndex, valid)
          : _chooseBotFollow(botIndex, valid);
      playCard(botIndex, choice);
    });
  }

  void _resolveTrick() {
    _isBusy = true;
    final token = _sessionToken;
    final winner = _currentWinningPlay().playerIndex;
    lastTrickWinner = winner;
    players[winner].tricksWon++;
    statusBanner = '${players[winner].name} won the trick!';
    _safeNotify();

    // Pause briefly so players see all 4 cards, then sweep them to the winner.
    _sweepTimer?.cancel();
    _sweepTimer = Timer(const Duration(milliseconds: 620), () {
      if (_isDisposed || token != _sessionToken) return;
      sweepingToPlayer = winner;
      _safeNotify();
    });

    _trickTimer?.cancel();
    _trickTimer = Timer(const Duration(milliseconds: 1020), () {
      if (_isDisposed || token != _sessionToken) return;
      currentTrick.clear();
      sweepingToPlayer = null;
      _isBusy = false;

      if (players.first.hand.isEmpty) {
        _finishRound();
      } else {
        currentTurnIndex = winner;
        statusBanner = '${players[winner].name} leads next trick';
        _safeNotify();
        if (!players[currentTurnIndex].isHuman) {
          _scheduleBotPlay();
        }
      }
    });
  }

  void _finishRound() {
    for (final p in players) {
      double score;
      if (p.tricksWon >= p.bid) {
        score = p.bid + (p.tricksWon - p.bid) * 0.1;
      } else {
        score = -p.bid.toDouble();
      }
      score = double.parse(score.toStringAsFixed(1));
      p.roundScores.add(score);
      p.totalScore = double.parse((p.totalScore + score).toStringAsFixed(1));
    }

    if (currentRound >= totalRounds) {
      phase = GamePhase.matchOver;
      final sorted = List<Player>.from(players)
        ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
      statusBanner = 'Match Over — ${sorted.first.name} wins!';
    } else {
      phase = GamePhase.roundOver;
      statusBanner = 'Round $currentRound Complete!';
    }
    _safeNotify();
  }

  void nextRound() {
    if (_isDisposed || phase != GamePhase.roundOver) return;
    currentRound++;
    dealerIndex = (dealerIndex + 1) % 4;
    _startRound();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelTimers();
    _emoteTimer?.cancel();
    super.dispose();
  }
}
