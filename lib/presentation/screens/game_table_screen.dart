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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ResultScreen()),
        );
      });
    }

    final notifier = ref.read(gameProvider.notifier);
    final human = state.players.firstWhere((p) => p.isHuman);
    final ai = state.players.firstWhere((p) => !p.isHuman);
    final isHumanTurn = state.current.isHuman;

    final screenWidth = MediaQuery.of(context).size.width;
    final handCount = human.hand.isEmpty ? 1 : human.hand.length;
    final double handCardWidth =
        ((screenWidth - 24) / handCount).clamp(32.0, 58.0);
    final double handCardHeight = handCardWidth * 1.45;

    return Scaffold(
      backgroundColor: kTableGreen,
      appBar: AppBar(
        backgroundColor: kTableGreen,
        title: Text(
          'Колода: ${state.deck.length}  |  Ряд: ${state.row.length}',
          style: const TextStyle(color: kGold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: kGold),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Рука ИИ (рубашки)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ИИ (${ai.cardCount}): ',
                    style: const TextStyle(color: kGold, fontSize: 12),
                  ),
                  for (int i = 0; i < ai.cardCount; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      width: 20,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.blue[900],
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: kGold, width: 1),
                      ),
                    ),
                ],
              ),
            ),

            // Комбинации (выкладки) ИИ и игрока
            if (ai.melds.isNotEmpty || human.melds.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: Colors.black26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ai.melds.isNotEmpty) ...[
                      const Text('Комбинации ИИ:',
                          style: TextStyle(color: kGold, fontSize: 11)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final meld in ai.melds)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Row(
                                  children: [
                                    for (final c in meld.cards)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 1),
                                        child: CardWidget(
                                          card: c,
                                          width: 26,
                                          height: 38,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (human.melds.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      const Text('Ваши комбинации:',
                          style: TextStyle(color: kGold, fontSize: 11)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final meld in human.melds)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Row(
                                  children: [
                                    for (final c in meld.cards)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 1),
                                        child: CardWidget(
                                          card: c,
                                          width: 26,
                                          height: 38,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Ряд / стол
            Expanded(
              child: Center(
                child: state.row.isEmpty
                    ? const Text('Ряд пуст',
                        style: TextStyle(color: Colors.white54))
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < state.row.length; i++)
                              Padding(
                                padding: const EdgeInsets.all(2),
                                child: CardWidget(
                                  card: state.row[i],
                                  width: 52,
                                  height: 76,
                                  onTap: isHumanTurn &&
                                          state.phase == TurnPhase.take
                                      ? () => notifier.takeFromRow(i)
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ),

            // Подсказка / статус хода
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                !isHumanTurn
                    ? 'Ход ИИ...'
                    : state.phase == TurnPhase.take
                        ? 'Возьмите карту из колоды или из ряда'
                        : state.phase == TurnPhase.meld
                            ? 'Выберите карты для комбинации или переходите к сбросу'
                            : 'Нажмите на карту в руке, чтобы сбросить её в ряд',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kGold, fontSize: 12),
              ),
            ),

            // Кнопки действий
            if (isHumanTurn && state.phase == TurnPhase.take)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ElevatedButton(
                  onPressed: state.deck.isEmpty ? null : notifier.takeFromDeck,
                  child: const Text('Взять из колоды'),
                ),
              ),

            if (isHumanTurn && state.phase == TurnPhase.meld)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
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
                      child: const Text('К сбросу'),
                    ),
                  ],
                ),
              ),

            // Рука игрока (всегда помещается по ширине)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              color: Colors.black26,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final card in human.hand)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: CardWidget(
                        card: card,
                        width: handCardWidth,
                        height: handCardHeight,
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
      ),
    );
  }
}
