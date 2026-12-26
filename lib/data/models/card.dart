enum Suit { spades, hearts, diamonds, clubs }

enum Rank {
  two(2), three(3), four(4), five(5), six(6), seven(7), eight(8),
  nine(9), ten(10), jack(11), queen(12), king(13), ace(14);

  const Rank(this.value);
  final int value;
}

/// Очки: 2–10 → 5, J/Q/K → 10, A → 15.
int cardPoints(Rank rank) {
  if (rank.value <= 10) return 5;
  if (rank.value <= 13) return 10;
  return 15;
}

class Card {
  final Suit? suit;
  final Rank? rank;
  final int? jokerId;

  const Card(Suit this.suit, Rank this.rank) : jokerId = null;
  const Card.joker(int this.jokerId) : suit = null, rank = null;

  bool get isJoker => jokerId != null;
  bool get isRed => suit == Suit.hearts || suit == Suit.diamonds;

  String get suitSymbol {
    switch (suit) {
      case Suit.spades: return '♠';
      case Suit.hearts: return '♥';
      case Suit.diamonds: return '♦';
      case Suit.clubs: return '♣';
      case null: return '🃏';
    }
  }

  String get rankSymbol {
    switch (rank) {
      case Rank.two: return '2';
      case Rank.three: return '3';
      case Rank.four: return '4';
      case Rank.five: return '5';
      case Rank.six: return '6';
      case Rank.seven: return '7';
      case Rank.eight: return '8';
      case Rank.nine: return '9';
      case Rank.ten: return '10';
      case Rank.jack: return 'J';
      case Rank.queen: return 'Q';
      case Rank.king: return 'K';
      case Rank.ace: return 'A';
      case null: return 'JOKER';
    }
  }

  @override
  String toString() => isJoker ? 'JOKER$jokerId' : '$rankSymbol$suitSymbol';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Card &&
          other.suit == suit &&
          other.rank == rank &&
          other.jokerId == jokerId;

  @override
  int get hashCode => Object.hash(suit, rank, jokerId);
}