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

    // Riffle-shuffle pause before dealing cards out one by one.
    _dealTimer = Timer(const Duration(milliseconds: 1100), () {
      if (_isDisposed || token != _sessionToken) return;
      _beginDealing(deck, token);
    });
  }

  void _beginDealing(List<PlayingCard> deck, int token) {
    phase = GamePhase.dealing;
    statusBanner = 'Round $currentRound/$totalRounds — Dealing cards...';
    int cardIndex = 0;
    _safeNotify();

    _dealTimer = Timer.periodic(const Duration(milliseconds: 38), (timer) {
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
    double strength = 0;
    int spades = 0;
    for (final c in hand) {
      if (c.suit == Suit.spades) {
        spades++;
        if (c.rank >= 13) {
          strength += 1.0;
        } else if (c.rank >= 11) {
          strength += 0.7;
        } else {
          strength += 0.35;
        }
      } else {
        if (c.rank == 14) {
          strength += 0.9;
        } else if (c.rank == 13) {
          strength += 0.55;
        }
      }
    }
    if (spades >= 5) strength += 0.6;
    return strength.round().clamp(1, 7);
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

    players[playerIndex].hand.remove(card);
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

      PlayingCard choice;
      if (currentTrick.isEmpty) {
        valid.sort((a, b) => b.rank.compareTo(a.rank));
        choice = valid.first;
      } else {
        final best = _currentWinningPlay();
        final ledSuit = currentTrick.first.card.suit;
        final winningCards =
            valid.where((c) => _beats(c, best.card, ledSuit)).toList();
        if (winningCards.isNotEmpty) {
          winningCards.sort((a, b) => a.rank.compareTo(b.rank));
          choice = winningCards.first;
        } else {
          valid.sort((a, b) => a.rank.compareTo(b.rank));
          choice = valid.first;
        }
      }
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
