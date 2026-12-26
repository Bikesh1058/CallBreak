import 'card_model.dart';

class Player {
  final int index;
  final String name;
  final bool isHuman;
  final String seatLabel;
  List<PlayingCard> hand;
  int bid;
  int tricksWon;
  double totalScore;
  List<double> roundScores;

  Player({
    required this.index,
    required this.name,
    required this.isHuman,
    required this.seatLabel,
    List<PlayingCard>? hand,
    this.bid = 0,
    this.tricksWon = 0,
    this.totalScore = 0.0,
    List<double>? roundScores,
  })  : hand = hand ?? [],
        roundScores = roundScores ?? [];
}
