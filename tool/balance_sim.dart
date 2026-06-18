import 'dart:math';

import 'package:fusion_stack/src/game_state.dart';

/// Run: dart run tool/balance_sim.dart
void main() {
  const runs = 300;
  final random = Random(7);
  var totalScore = 0;
  var totalCoins = 0;
  var gameOvers = 0;

  for (var i = 0; i < runs; i++) {
    final state = GameState(random: random);
    state.upgradeLevels['stronger_blocks'] = 2;
    state.upgradeLevels['slower_fall'] = 1;
    state.startRun();

    var moves = 0;
    while (!state.runGameOver && moves < 120) {
      final action = random.nextInt(3);
      switch (action) {
        case 0:
          state.moveLeft();
        case 1:
          state.moveRight();
        case 2:
          state.hardDrop(DateTime.now());
      }
      moves++;
    }

    if (state.runGameOver) {
      gameOvers++;
    }
    state.finalizeRun();
    totalScore += state.bestRunScore;
    totalCoins += state.coins;
  }

  // ignore: avoid_print
  print('Simulated $runs runs');
  // ignore: avoid_print
  print('Avg best score: ${(totalScore / runs).toStringAsFixed(1)}');
  // ignore: avoid_print
  print('Avg coins after: ${(totalCoins / runs).toStringAsFixed(1)}');
  // ignore: avoid_print
  print('Game over rate: ${(gameOvers / runs * 100).toStringAsFixed(1)}%');
}
