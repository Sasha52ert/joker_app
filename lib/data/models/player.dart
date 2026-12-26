import 'card.dart';
import 'meld.dart';

class Player {
  Player({required this.id, required this.name, this.isHuman = false});

  final int id;
  final String name;
  final bool isHuman;
  final List<Card> hand = [];
  final List<Meld> melds = [];

  bool get hasCards => hand.isNotEmpty;
  int get cardCount => hand.length;

  int get meldsScore => melds.fold(0, (s, m) => s + m.score);

  int get handScore =>
      hand.fold(0, (s, c) => s + (c.isJoker ? 15 : cardPoints(c.rank!)));

  /// Итоговый счёт: выкладки в плюс, карты на руке в минус.
  int get totalScore => meldsScore - handScore;
}