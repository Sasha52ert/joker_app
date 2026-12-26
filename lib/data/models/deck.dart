import 'dart:math';
import 'card.dart';

class Deck {
  Deck._(this._cards);

  factory Deck.shuffled([Random? rnd]) {
    final r = rnd ?? Random();
    final cards = <Card>[
      for (final s in Suit.values)
        for (final rk in Rank.values) Card(s, rk),
      const Card.joker(0),
      const Card.joker(1),
    ];
    cards.shuffle(r);
    return Deck._(cards);
  }

  final List<Card> _cards;

  int get length => _cards.length;
  bool get isEmpty => _cards.isEmpty;

  Card? draw() => _cards.isEmpty ? null : _cards.removeLast();
}