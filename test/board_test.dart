import 'package:flutter_test/flutter_test.dart';
import 'package:fusion_stack/src/board.dart';
import 'package:fusion_stack/src/game_state.dart';

void main() {
  group('Board merge', () {
    test('merges horizontal pairs', () {
      final board = Board(cols: 5);
      board.grid[7] = [2, 2, 0, 0, 0];

      board.resolveMerges();

      expect(board.grid[7][0], 4);
    });

    test('merges three twos with gravity', () {
      final board = Board(cols: 5);
      board.grid[7] = [2, 2, 2, 0, 0];

      board.resolveMerges();

      expect(board.grid[7][0], 4);
      expect(board.grid[7][2], 2);
    });

    test('merges vertical stack', () {
      final board = Board(cols: 5);
      board.grid[6][2] = 2;
      board.grid[7][2] = 2;

      board.resolveMerges();

      expect(board.grid[7][2], 4);
      expect(board.grid[6][2], 0);
    });

    test('moveToColumn slides along open path', () {
      final board = Board(cols: 5);
      board.activeValue = 2;
      board.activeRow = 3;
      board.activeCol = 2;

      expect(board.moveToColumn(4), isTrue);
      expect(board.activeCol, 4);

      expect(board.moveToColumn(0), isTrue);
      expect(board.activeCol, 0);
    });

    test('moveToColumn stops at blocked cell', () {
      final board = Board(cols: 5);
      board.activeValue = 2;
      board.activeRow = 3;
      board.activeCol = 0;
      board.grid[3][2] = 4;

      expect(board.moveToColumn(4), isTrue);
      expect(board.activeCol, 1);
    });

    test('moveToColumn no-op when already in column', () {
      final board = Board(cols: 5);
      board.activeValue = 2;
      board.activeRow = 0;
      board.activeCol = 2;

      expect(board.moveToColumn(2), isFalse);
    });

    test('active piece falls and locks at bottom', () {
      final board = Board(cols: 5);
      board.activeValue = 2;
      board.activeRow = 0;
      board.activeCol = 2;
      board.nextValue = 4;

      board.hardDrop();
      board.lockActivePiece();

      expect(board.grid[7][2], 2);
      expect(board.hasActivePiece, isFalse);
    });

    test('anchored merge keeps result at landing cell on the right', () {
      final board = Board(cols: 5);
      board.grid[7][0] = 2;

      board.activeValue = 2;
      board.activeRow = 7;
      board.activeCol = 1;
      board.lockActivePiece();

      expect(board.grid[7][0], 0);
      expect(board.grid[7][1], 4);
    });

    test('anchored merge keeps result at landing cell on the left', () {
      final board = Board(cols: 5);
      board.grid[7][1] = 2;

      board.activeValue = 2;
      board.activeRow = 7;
      board.activeCol = 0;
      board.lockActivePiece();

      expect(board.grid[7][0], 4);
      expect(board.grid[7][1], 0);
    });

    test('anchored merge chains into newly formed tile', () {
      final board = Board(cols: 5);
      board.grid[7][0] = 2;
      board.grid[7][1] = 4;

      board.activeValue = 2;
      board.activeRow = 6;
      board.activeCol = 0;
      board.lockActivePiece();

      expect(board.grid[7][0], 8);
      expect(board.grid[7][1], 0);
      expect(board.grid[6][0], 0);
    });
  });

  group('GameState', () {
    test('startRun spawns active piece', () {
      final state = GameState();
      state.startRun();

      expect(state.board.hasActivePiece, isTrue);
      expect(state.runGameOver, isFalse);
    });

    test('wider board upgrade adds column', () {
      final state = GameState();
      state.coins = 200;
      state.buyUpgrade('wider_board');

      expect(state.columnCount, 6);
    });

    test('startRun uses wider board columns', () {
      final state = GameState();
      state.coins = 200;
      state.buyUpgrade('wider_board');
      state.startRun();

      expect(state.board.cols, 6);
      expect(state.board.grid.every((row) => row.length == 6), isTrue);
    });

    test('game over when stack is full', () {
      final state = GameState();
      state.startRun();
      state.board.grid = List.generate(
        Board.defaultRows,
        (_) => List<int>.filled(5, 2),
      );
      state.board.activeRow = null;
      state.board.activeValue = null;
      final spawned = state.board.spawn();

      expect(spawned, isFalse);
    });

    test('undo restores snapshot', () {
      final state = GameState();
      state.startRun();
      state.moveLeft();
      expect(state.lastSnapshot, isNotNull);

      expect(state.undoLastMove(), isTrue);
      expect(state.undoUsedThisRun, isTrue);
    });

    test('finalize run doubles coins when requested', () {
      final state = GameState();
      state.startRun();
      state.runCoins = 20;
      state.runGameOver = true;
      state.doubleCoinsUsedThisRun = true;
      state.finalizeRun(applyDoubleCoins: true);

      expect(state.coins, 40);
      expect(state.totalRuns, 1);
    });

    test('finalize run adds coins', () {
      final state = GameState();
      state.startRun();
      state.runCoins = 20;
      state.runGameOver = true;
      state.finalizeRun();

      expect(state.coins, 20);
      expect(state.totalRuns, 1);
    });
  });
}
