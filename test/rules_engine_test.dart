import 'package:flutter_test/flutter_test.dart';
import 'package:joker_app/data/models/card.dart';
import 'package:joker_app/data/models/meld.dart';
import 'package:joker_app/domain/rules_engine.dart';

void main() {
  const e = RulesEngine();

  group('Сеты', () {
    test('8♠ 8♥ 8♦ — валидный сет', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
        const Card(Suit.diamonds, Rank.eight),
      ]);
      expect(m, isNotNull);
      expect(m!.type, MeldType.set);
      expect(m.score, 15);
    });

    test('8♠ 8♥ JOKER — сет с джокером', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
        const Card.joker(0),
      ]);
      expect(m, isNotNull);
      expect(m!.type, MeldType.set);
      expect(m.score, 15);
    });

    test('8♠ 8♥ 8♦ 8♣ — сет из 4 карт', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
        const Card(Suit.diamonds, Rank.eight),
        const Card(Suit.clubs, Rank.eight),
      ]);
      expect(m, isNotNull);
      expect(m!.score, 20);
    });

    test('8♠ 8♥ 9♦ — не сет', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
        const Card(Suit.diamonds, Rank.nine),
      ]), isNull);
    });

    test('дубль масти — невалидно', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.diamonds, Rank.eight),
      ]), isNull);
    });

    test('5 карт в сете — недопустимо', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
        const Card(Suit.diamonds, Rank.eight),
        const Card(Suit.clubs, Rank.eight),
        const Card.joker(0),
      ]), isNull);
    });
  });

  group('Раны', () {
    test('J♠ Q♠ K♠ — валидный ран', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.jack),
        const Card(Suit.spades, Rank.queen),
        const Card(Suit.spades, Rank.king),
      ]);
      expect(m, isNotNull);
      expect(m!.type, MeldType.run);
      expect(m.score, 30);
    });

    test('5♠ 6♠ 7♠ — ран', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.five),
        const Card(Suit.spades, Rank.six),
        const Card(Suit.spades, Rank.seven),
      ]);
      expect(m, isNotNull);
      expect(m!.score, 15);
    });

    test('5♠ 6♠ JOKER — джокер закрывает 7♠', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.five),
        const Card(Suit.spades, Rank.six),
        const Card.joker(0),
      ]);
      expect(m, isNotNull);
      expect(m!.type, MeldType.run);
      expect(m.score, 15);
    });

    test('5♠ 8♠ JOKER — дырка слишком большая', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.five),
        const Card(Suit.spades, Rank.eight),
        const Card.joker(0),
      ]), isNull);
    });

    test('Q♠ K♠ JOKER — джокер как A♠', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.queen),
        const Card(Suit.spades, Rank.king),
        const Card.joker(0),
      ]);
      expect(m, isNotNull);
      expect(m!.score, 35);
    });

    test('A♠ 2♠ JOKER — туз младший', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.ace),
        const Card(Suit.spades, Rank.two),
        const Card.joker(0),
      ]);
      expect(m, isNotNull);
      expect(m!.score, 25);
    });

    test('K♠ A♠ 2♠ — невалидно', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.king),
        const Card(Suit.spades, Rank.ace),
        const Card(Suit.spades, Rank.two),
      ]), isNull);
    });

    test('разные масти — не ран', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.five),
        const Card(Suit.hearts, Rank.six),
        const Card(Suit.diamonds, Rank.seven),
      ]), isNull);
    });

    test('5♠ 6♠ 8♠ — разрыв без джокера', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.five),
        const Card(Suit.spades, Rank.six),
        const Card(Suit.spades, Rank.eight),
      ]), isNull);
    });

    test('K♠ JOKER JOKER — вариант Q-K-A (score 35)', () {
      final m = e.validateMeld([
        const Card(Suit.spades, Rank.king),
        const Card.joker(0),
        const Card.joker(1),
      ]);
      expect(m, isNotNull);
      expect(m!.type, MeldType.run);
      expect(m.score, 35);
    });
  });

  group('Граничные случаи', () {
    test('2 карты — не выкладка', () {
      expect(e.validateMeld([
        const Card(Suit.spades, Rank.eight),
        const Card(Suit.hearts, Rank.eight),
      ]), isNull);
    });

    test('пустой список — не выкладка', () {
      expect(e.validateMeld([]), isNull);
    });

    test('очки: 2–10 = 5, J/Q/K = 10, A = 15', () {
      expect(cardPoints(Rank.two), 5);
      expect(cardPoints(Rank.ten), 5);
      expect(cardPoints(Rank.jack), 10);
      expect(cardPoints(Rank.king), 10);
      expect(cardPoints(Rank.ace), 15);
    });

    test('джокер на руке = 15 очков', () {
      expect(e.cardValue(const Card.joker(0)), 15);
    });
  });
}