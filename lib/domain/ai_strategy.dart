import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/card.dart';
import '../../data/models/deck.dart';
import '../../data/models/game_state.dart';
import '../../data/models/player.dart';
import '../../domain/ai_strategy.dart';
import '../../domain/rules_engine.dart';

final rulesEngineProvider = Provider((_) => const RulesEngine());

final gameProvider =
    StateNotifierProvider<GameNotifier, GameState?>((_) => GameNotifier());

class GameNotifier extends StateNotifier<GameState?> {
  GameNotifier() : super(null);

  final _engine = const RulesEngine();

  void startGame({Difficulty difficulty = Difficulty.normal}) {
    final deck = Deck.shuffled();
    final players = [
      Player(id: 0, name: 'Вы', isHuman: true),
      Player(id: 1, name: 'ИИ', isHuman: false),
    ];

    // Раздача строго по 7 карт каждому
    for (int i = 0; i < 7; i++) {
      for (final p in players) {
        final c = deck.draw();
        if (c != null) p.hand.add(c);
      }
    }

    // Стартовая карта ряда
    final startCard = deck.draw();
    final row = <Card>[if (startCard != null) startCard];

    state = GameState(
      players: players,
      deck: deck,
      row: row,
      currentPlayerIndex: 0,
      phase: TurnPhase.take,
      difficulty: difficulty,
    );
    _maybeAITurn();
  }

  void takeFromDeck() {
    final s = state;
    if (s == null || s.phase != TurnPhase.take) return;
    final c = s.deck.draw();
    if (c == null) return;
    s.current.hand.add(c);
    s.tookFromRow = false;
    s.phase = TurnPhase.meld;
    state = s.copyWith(phase: TurnPhase.meld, tookFromRow: false);
  }

  void takeFromRow(int index) {
    final s = state;
    if (s == null || s.phase != TurnPhase.take) return;
    if (!_engine.canTakeFromRow(index, s.row.length)) return;
    final taken = s.row.sublist(index);
    s.row.removeRange(index, s.row.length);
    s.current.hand.addAll(taken);
    s.tookFromRow = true;
    s.phase = TurnPhase.meld;
    state = s.copyWith(phase: TurnPhase.meld, tookFromRow: true);
  }

  bool meldCards(List<Card> selected) {
    final s = state;
    if (s == null || s.phase != TurnPhase.meld) return false;
    final meld = _engine.validateMeld(selected);
    if (meld == null) return false;
    for (final c in selected) {
      if (!s.current.hand.contains(c)) return false;
    }
    for (final c in selected) {
      s.current.hand.remove(c);
    }
    s.current.melds.add(meld);
    state = s.copyWith();

    if (s.current.hand.isEmpty) {
      _endRound(endedBy: s.current.id);
    }
    return true;
  }

  /// После выкладок игрок обязан сбросить 1 карту в ряд (чтобы рука не росла).
  void proceedToDiscard() {
    final s = state;
    if (s == null || s.phase != TurnPhase.meld) return;
    if (s.current.hand.isEmpty) {
      _endRound(endedBy: s.current.id);
      return;
    }
    s.phase = TurnPhase.discard;
    state = s.copyWith(phase: TurnPhase.discard);
  }

  void discardCard(Card card) {
    final s = state;
    if (s == null || s.phase != TurnPhase.discard) return;
    if (!s.current.hand.contains(card)) return;
    s.current.hand.remove(card);
    s.row.add(card);
    if (s.current.hand.isEmpty) {
      _endRound(endedBy: s.current.id);
    } else {
      _endTurn();
    }
  }

  void _endTurn() {
    final s = state!;
    s.currentPlayerIndex = (s.currentPlayerIndex + 1) % s.players.length;
    s.phase = TurnPhase.take;
    s.tookFromRow = false;
    state = s.copyWith(
      currentPlayerIndex: s.currentPlayerIndex,
      phase: TurnPhase.take,
      tookFromRow: false,
    );
    _maybeAITurn();
  }

  void _endRound({required int endedBy}) {
    final s = state!;
    s.isFinished = true;
    state = s.copyWith(isFinished: true, roundEndedBy: endedBy);
  }

  void _maybeAITurn() {
    final s = state;
    if (s == null || s.isFinished) return;
    if (s.current.isHuman) return;
    Future.delayed(const Duration(milliseconds: 700), _aiTurn);
  }

  void _aiTurn() {
    final s = state;
    if (s == null || s.isFinished) return;
    final ai = AiStrategy(engine: _engine, difficulty: s.difficulty);
    ai.executeTurn(s, this);
  }
}
