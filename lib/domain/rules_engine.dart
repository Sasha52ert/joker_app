import '../data/models/card.dart';
import '../data/models/meld.dart';

/// Чистая логика правил Joker.
class RulesEngine {
  const RulesEngine();

  /// Проверяет, является ли набор карт корректной выкладкой (мин. 3 карты).
  Meld? validateMeld(List<Card> cards) {
    if (cards.length < 3) return null;
    final setMeld = _trySet(cards);
    final runMeld = _tryRun(cards);
    if (setMeld != null && runMeld != null) {
      return setMeld.score >= runMeld.score ? setMeld : runMeld;
    }
    return setMeld ?? runMeld;
  }

  Meld? _trySet(List<Card> cards) {
    if (cards.length > 4) return null;
    final regular = cards.where((c) => !c.isJoker).toList();
    final jokers = cards.where((c) => c.isJoker).toList();
    if (regular.isEmpty) return null;

    final rank = regular.first.rank!;
    if (regular.any((c) => c.rank != rank)) return null;

    final suits = regular.map((c) => c.suit).toSet();
    if (suits.length != regular.length) return null;

    final missing = 4 - regular.length;
    if (jokers.length > missing) return null;

    return Meld(
      type: MeldType.set,
      cards: cards,
      resolvedRanks: List.filled(cards.length, rank),
    );
  }

  Meld? _tryRun(List<Card> cards) {
    final regular = cards.where((c) => !c.isJoker).toList();
    final jokers = cards.where((c) => c.isJoker).toList();
    if (regular.isEmpty) return null;

    final suit = regular.first.suit!;
    if (regular.any((c) => c.suit != suit)) return null;

    final high = _resolveRun(regular, jokers.length, aceValue: 14);
    final low = _resolveRun(regular, jokers.length, aceValue: 1);

    List<Rank>? best;
    int bestScore = -1;
    for (final r in [high, low]) {
      if (r == null) continue;
      final s = r.fold(0, (acc, rk) => acc + cardPoints(rk));
      if (s > bestScore) {
        bestScore = s;
        best = r;
      }
    }
    if (best == null) return null;

    return Meld(type: MeldType.run, cards: cards, resolvedRanks: best);
  }

  List<Rank>? _resolveRun(List<Card> regular, int jokerCount,
      {required int aceValue}) {
    final values = regular
        .map((c) => c.rank == Rank.ace ? aceValue : c.rank!.value)
        .toList()
      ..sort();

    for (int i = 1; i < values.length; i++) {
      if (values[i] == values[i - 1]) return null;
    }

    int gaps = 0;
    for (int i = 1; i < values.length; i++) {
      gaps += values[i] - values[i - 1] - 1;
    }
    if (gaps > jokerCount) return null;

    final remaining = jokerCount - gaps;
    final minAllowed = aceValue == 14 ? 2 : 1;
    final maxAllowed = aceValue == 14 ? 14 : 13;

    int highExt = (maxAllowed - values.last).clamp(0, remaining);
    int lowExt = (remaining - highExt).clamp(0, values.first - minAllowed);
    if (highExt + lowExt < remaining) return null;

    final start = values.first - lowExt;
    final end = values.last + highExt;
    final result = <Rank>[];
    for (int v = start; v <= end; v++) {
      result.add(_valueToRank(v));
    }
    return result;
  }

  Rank _valueToRank(int v) {
    if (v == 1 || v == 14) return Rank.ace;
    return Rank.values.firstWhere((r) => r.value == v);
  }

  bool canTakeFromRow(int index, int rowLength) =>
      index >= 0 && index < rowLength;

  bool mustDiscard({required bool tookFromRow}) => tookFromRow;

  int cardValue(Card c) => c.isJoker ? 15 : cardPoints(c.rank!);
}