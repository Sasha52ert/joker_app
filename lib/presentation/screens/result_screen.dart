import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../state/game_provider.dart';
import 'game_table_screen.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final human = state.players.firstWhere((p) => p.isHuman);
    final ai = state.players.firstWhere((p) => !p.isHuman);

    final humanScore = human.totalScore;
    final aiScore = ai.totalScore;
    final humanWon = humanScore >= aiScore;

    return Scaffold(
      backgroundColor: kTableGreen,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                humanWon ? '🎉 Вы победили!' : '😢 Вы проиграли',
                style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold, color: kGold),
              ),
              const SizedBox(height: 30),
              Text('Ваш счёт: $humanScore',
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
              Text('Счёт ИИ: $aiScore',
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  ref.read(gameProvider.notifier).startGame();
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => const GameTableScreen()));
                },
                child: const Text('Играть ещё'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('В меню'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}