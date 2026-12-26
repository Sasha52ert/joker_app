import 'dart:math';
import '../data/models/card.dart';
import '../data/models/game_state.dart';
import '../presentation/state/game_provider.dart';
import 'rules_engine.dart';

class AiStrategy {
  AiStrategy({required this.engine, required this.difficulty});

  final RulesEngine engine;
  final Difficulty difficulty;
  final _rand = Random();

  void executeTurn(GameState s, GameNotifier notifier) {
    if (s.phase == TurnPhase.take) {
      _take(s, notifier);
    } else if (s.phase == TurnPhase.meld) {
      _meld(s, notifier);
    } else if (s.phase == TurnPhase.discard) {
      _discard(s, notifier);
    }
  }

  void _take(GameState s, GameNotifier notifier) {
    if (s.deck.isEmpty && s.row.isNotEmpty) {
      notifier.takeFromRow(s.row.length - 1);
      _scheduleMeld(notifier);
      return;
    }

    if (difficulty == Difficulty.easy) {
      if (s.row.isNotEmpty && _rand.nextBool()) {
        notifier.takeFromRow(s.row.length - 1);
      } else {
        notifier.takeFromDeck();
      }
    } else {
      final top = s.row.isNotEmpty ? s.row.last : null;
      if (top != null && _helpsHand(s.current.hand, top)) {
        notifier.takeFromRow(s.row.length - 1);
      } else {
        notifier.takeFromDeck();
      }
    }
    _scheduleMeld(notifier);
  }

  void _scheduleMeld(GameNotifier notifier) {
    Future.delayed(const Duration(milliseconds: 300), () {
      final s = notifier.state;
      if (s != null && s.phase == TurnPhase.meld && !s.isFinished) {
        _meld(s, notifier);
      }
    });
  }

  void _meld(GameState s, GameNotifier notifier) {
    final meld = _findBestMeld(s.current.hand);
    if (meld != null) {
      notifier.meldCards(meld);
      final after = notifier.state;
      if (after == null || after.isFinished) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        final s2 = notifier.state;
        if (s2 == null || s2.isFinished) return;
        if (s2.phase == TurnPhase.meld) {
          notifier.proceedToDiscard();
          final s3 = notifier.state;
          if (s3 != null && s3.phase == TurnPhase.discard) {
            _discard(s3, notifier);
          }
        }
      });
    } else {
      notifier.proceedToDiscard();
      final s2 = notifier.state;
      if (s2 != null && s2.phase == TurnPhase.discard) {
        _discard(s2, notifier);
      }
    }
  }

  void _discard(GameState s, GameNotifier notifier) {
    final card = _chooseDiscard(s.current.hand);
    if (card != null) notifier.discardCard(card);
  }

  bool _helpsHand(List<Card> hand, Card top) {
    for (int i = 0; i < hand.length; i++) {
      for (int j = i + 1; j < hand.length; j++) {
        if (engine.validateMeld([hand[i], hand[j], top]) != null) return true;
      }
    }
    return false;
  }

  List<Card>? _findBestMeld(List<Card> hand) {
    List<Card>? best;
    int bestScore = -1;
    for (int i = 0; i < hand.length; i++) {
      for (int j = i + 1; j < hand.length; j++) {
        for (int k = j + 1; k < hand.length; k++) {
          final test = [hand[i], hand[j], hand[k]];
          final m = engine.validateMeld(test);
          if (m != null && m.score > bestScore) {
            bestScore = m.score;
            best = test;
          }
        }
      }
    }
    return best;
  }

  Card? _chooseDiscard(List<Card> hand) {
    if (hand.isEmpty) return null;
    if (difficulty == Difficulty.easy) {
      return hand[_rand.nextInt(hand.length)];
    }
    Card? pick;
    int minScore = 999999;
    for (final c in hand) {
      final useful = _usefulness(c, hand);
      final score = (c.isJoker ? 100 : engine.cardValue(c)) + useful * 1000;
      if (score < minScore) {
        minScore = score;
        pick = c;
      }
    }
    return pick;
  }

  int _usefulness(Card c, List<Card> hand) {
    if (c.isJoker) return 999;
    int links = 0;
    for (final o in hand) {
      if (o == c || o.isJoker) continue;
      if (o.rank == c.rank && o.suit != c.suit) links++;
      if (o.suit == c.suit && (o.rank!.value - c.rank!.value).abs() <= 2) {
        links++;
      }
    }
    return links;
  }
}