import 'card.dart';

enum MeldType { run, set }

class Meld {
  final MeldType type;
  final List<Card> cards;
  final List<Rank> resolvedRanks;

  const Meld({
    required this.type,
    required this.cards,
    required this.resolvedRanks,
  });

  int get score => resolvedRanks.fold(0, (s, r) => s + cardPoints(r));

  @override
  String toString() =>
      'Meld(${type == MeldType.run ? "run" : "set"}, '
      '${resolvedRanks.map((r) => r.value).toList()}, score=$score)';
}