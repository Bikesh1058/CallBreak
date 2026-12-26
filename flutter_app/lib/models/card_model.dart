enum Suit { spades, hearts, diamonds, clubs }

class PlayingCard {
  final Suit suit;
  final int rank; // 2..14 (11=J, 12=Q, 13=K, 14=A)

  const PlayingCard({required this.suit, required this.rank});

  String get id => '${suit.name}_$rank';

  bool get isRed => suit == Suit.hearts || suit == Suit.diamonds;

  String get suitSymbol {
    switch (suit) {
      case Suit.spades:
        return '♠';
      case Suit.hearts:
        return '♥';
      case Suit.diamonds:
        return '♦';
      case Suit.clubs:
        return '♣';
    }
  }

  String get rankLabel {
    switch (rank) {
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      case 14:
        return 'A';
      default:
        return rank.toString();
    }
  }

  Map<String, dynamic> toJson() => {'suit': suit.name, 'rank': rank};

  factory PlayingCard.fromJson(Map<String, dynamic> json) {
    return PlayingCard(
      suit: Suit.values.firstWhere((s) => s.name == json['suit']),
      rank: json['rank'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayingCard && suit == other.suit && rank == other.rank;

  @override
  int get hashCode => Object.hash(suit, rank);
}
