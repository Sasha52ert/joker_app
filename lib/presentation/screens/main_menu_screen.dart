import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../state/game_provider.dart';
import 'game_table_screen.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🃏 JOKER', style: TextStyle(
              fontSize: 42, fontWeight: FontWeight.bold, color: kGold)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                ref.read(gameProvider.notifier).startGame();
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const GameTableScreen()));
              },
              child: const Text('Играть'),
            ),
          ],
        ),
      ),
    );
  }
}