import 'card.dart';
import 'deck.dart';
import 'player.dart';

enum TurnPhase { take, meld, discard, finished }
enum Difficulty { easy, normal, hard }

class GameState {
  GameState({
    required this.players,
    required this.deck,
    required this.row,
    required this.currentPlayerIndex,
    required this.phase,
    required this.difficulty,
    this.tookFromRow = false,
    this.isFinished = false,
    this.roundEndedBy = -1,
  });

  final List<Player> players;
  final Deck deck;
  final List<Card> row;
  int currentPlayerIndex;
  TurnPhase phase;
  final Difficulty difficulty;
  bool tookFromRow;
  bool isFinished;
  int roundEndedBy;

  Player get current => players[currentPlayerIndex];

  GameState copyWith({
    List<Player>? players,
    Deck? deck,
    List<Card>? row,
    int? currentPlayerIndex,
    TurnPhase? phase,
    Difficulty? difficulty,
    bool? tookFromRow,
    bool? isFinished,
    int? roundEndedBy,
  }) {
    return GameState(
      players: players ?? this.players,
      deck: deck ?? this.deck,
      row: row ?? this.row,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      phase: phase ?? this.phase,
      difficulty: difficulty ?? this.difficulty,
      tookFromRow: tookFromRow ?? this.tookFromRow,
      isFinished: isFinished ?? this.isFinished,
      roundEndedBy: roundEndedBy ?? this.roundEndedBy,
    );
  }
}