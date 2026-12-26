import 'package:flutter/material.dart' hide Card;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/card.dart';
import '../../data/models/game_state.dart';
import '../state/game_provider.dart';
import '../widgets/card_widget.dart';
import 'result_screen.dart';

class GameTableScreen extends ConsumerStatefulWidget {
  const GameTableScreen({super.key});

  @override
  ConsumerState<GameTableScreen> createState() => _GameTableScreenState();
}

class _GameTableScreenState extends ConsumerState<GameTableScreen> {
  final _selected = <Card>[];

  void _toggle(Card c) {
    setState(() {
      if (_selected.contains(c)) {
        _selected.remove(c);
      } else {
        _selected.add(c);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (state.isFinished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => const ResultScreen(),
        ));
      });
    }

    final notifier = ref.read(gameProvider.notifier);
    final human = state.players.firstWhere((p) => p.isHuman);
    final isHumanTurn = state.current.isHuman;

    return Scaffold(
      backgroundColor: kTableGreen,
      appBar: AppBar(
        backgroundColor: kTableGreen,
        title: Text(
            'Колода: ${state.deck.length}  |  Ряд: ${state.row.length}',
            style: const TextStyle(color: kGold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: kGold),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < state.players[1].cardCount; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 28, height: 42,
                    decoration: BoxDecoration(
                      color: Colors.blue[900],
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: kGold, width: 1),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 100,
            child: state.row.isEmpty
                ? const Center(child: Text('Ряд пуст',
                    style: TextStyle(color: Colors.white54)))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = state.row.length > 5
                              ? state.row.length - 5
                              : 0;
                          i < state.row.length;
                          i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: CardWidget(
                            card: state.row[i],
                            onTap: isHumanTurn && state.phase == TurnPhase.take
                                ? () => notifier.takeFromRow(i)
                                : null,
                          ),
                        ),
                    ],
                  ),
          ),
          if (isHumanTurn && state.phase == TurnPhase.take)
            Padding(
              padding: const EdgeInsets.all(6),
              child: ElevatedButton(
                onPressed: state.deck.isEmpty ? null : notifier.takeFromDeck,
                child: const Text('Взять из колоды'),
              ),
            ),
          if (isHumanTurn && state.phase == TurnPhase.meld)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _selected.isEmpty
                        ? null
                        : () {
                            final ok =
                                notifier.meldCards(List.of(_selected));
                            if (ok) setState(() => _selected.clear());
                          },
                    child: const Text('Выложить'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _selected.clear());
                      notifier.proceedToDiscard();
                    },
                    child: Text(state.tookFromRow ? 'К сбросу' : 'Пропустить'),
                  ),
                ],
              ),
            ),
          if (isHumanTurn && state.phase == TurnPhase.discard)
            const Padding(
              padding: EdgeInsets.all(6),
              child: Text('Нажмите на карту, чтобы сбросить',
                  style: TextStyle(color: kGold)),
            ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: Colors.black26,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final card in human.hand)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: CardWidget(
                      card: card,
                      selected: _selected.contains(card),
                      onTap: () {
                        if (!isHumanTurn) return;
                        if (state.phase == TurnPhase.discard) {
                          notifier.discardCard(card);
                        } else if (state.phase == TurnPhase.meld) {
                          _toggle(card);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
