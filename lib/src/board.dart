import 'dart:math';

/// Grid-based drop-and-merge board for Fusion Stack.
class Board {
  Board({
    required this.cols,
    this.rows = 8,
    List<List<int>>? grid,
    this.activeRow,
    this.activeCol,
    this.activeValue,
    this.nextValue,
    Random? random,
  })  : grid = grid ?? _emptyGrid(rows, cols),
        _random = random ?? Random();

  static const baseCols = 5;
  static const defaultRows = 8;

  int cols;
  final int rows;
  List<List<int>> grid;
  int? activeRow;
  int? activeCol;
  int? activeValue;
  int? nextValue;
  final Random _random;

  bool get hasActivePiece => activeValue != null;

  bool get isGameOver => !hasActivePiece && nextValue == null;

  static List<List<int>> _emptyGrid(int rows, int cols) =>
      List.generate(rows, (_) => List<int>.filled(cols, 0));

  static BoardLayoutMetrics layoutMetrics({
    required double availW,
    required double availH,
    required int cols,
    int rows = defaultRows,
    double gap = 2.0,
  }) {
    final cellFromW = (availW - gap * (cols + 1)) / cols;
    final cellFromH = (availH - gap * (rows + 1)) / rows;
    final cellSize = min(cellFromW, cellFromH);
    return BoardLayoutMetrics(
      cellSize: cellSize,
      boardWidth: cellSize * cols + gap * (cols + 1),
      boardHeight: cellSize * rows + gap * (rows + 1),
      stride: cellSize + gap,
    );
  }

  Board copy() => Board(
        cols: cols,
        rows: rows,
        grid: grid.map(List<int>.from).toList(),
        activeRow: activeRow,
        activeCol: activeCol,
        activeValue: activeValue,
        nextValue: nextValue,
        random: _random,
      );

  void reset({required int columnCount}) {
    cols = columnCount;
    grid = _emptyGrid(rows, columnCount);
    activeRow = null;
    activeCol = null;
    activeValue = null;
    nextValue = null;
  }

  int rollBlockValue({int strongerBlocksLevel = 0}) {
    final fourChance = 0.15 + strongerBlocksLevel * 0.05;
    return _random.nextDouble() < fourChance ? 4 : 2;
  }

  bool spawn({int strongerBlocksLevel = 0}) {
    final spawnCol = cols ~/ 2;
    if (grid[0][spawnCol] != 0) {
      activeRow = null;
      activeCol = null;
      activeValue = null;
      nextValue = null;
      return false;
    }

    activeValue = nextValue ?? rollBlockValue(strongerBlocksLevel: strongerBlocksLevel);
    nextValue = rollBlockValue(strongerBlocksLevel: strongerBlocksLevel);
    activeRow = 0;
    activeCol = spawnCol;
    return true;
  }

  bool canMoveHorizontal(int delta) {
    if (!hasActivePiece || activeCol == null || activeRow == null) {
      return false;
    }
    final targetCol = activeCol! + delta;
    if (targetCol < 0 || targetCol >= cols) {
      return false;
    }
    return grid[activeRow!][targetCol] == 0;
  }

  bool moveHorizontal(int delta) {
    if (!canMoveHorizontal(delta)) {
      return false;
    }
    activeCol = activeCol! + delta;
    return true;
  }

  bool moveToColumn(int targetCol) {
    if (!hasActivePiece || activeCol == null) {
      return false;
    }
    final clamped = targetCol.clamp(0, cols - 1);
    if (clamped == activeCol) {
      return false;
    }

    var changed = false;
    while (activeCol! < clamped && moveHorizontal(1)) {
      changed = true;
    }
    while (activeCol! > clamped && moveHorizontal(-1)) {
      changed = true;
    }
    return changed;
  }

  bool canFall() {
    if (!hasActivePiece || activeRow == null || activeCol == null) {
      return false;
    }
    final nextRow = activeRow! + 1;
    if (nextRow >= rows) {
      return false;
    }
    return grid[nextRow][activeCol!] == 0;
  }

  bool stepFall() {
    if (!canFall()) {
      return false;
    }
    activeRow = activeRow! + 1;
    return true;
  }

  void hardDrop() {
    while (stepFall()) {}
  }

  MergeResult lockActivePiece() {
    if (!hasActivePiece || activeRow == null || activeCol == null) {
      return const MergeResult();
    }

    final lockRow = activeRow!;
    final lockCol = activeCol!;
    grid[lockRow][lockCol] = activeValue!;
    activeRow = null;
    activeCol = null;
    activeValue = null;

    return resolveMerges(anchorRow: lockRow, anchorCol: lockCol);
  }

  /// Merge adjacent equal tiles. With an anchor, chains absorb into the landing cell.
  MergeResult resolveMerges({int? anchorRow, int? anchorCol}) {
    if (anchorRow != null && anchorCol != null) {
      return _resolveMergesFromAnchor(anchorRow, anchorCol);
    }

    return _resolveMergesGlobal();
  }

  MergeResult _resolveMergesFromAnchor(int anchorRow, int anchorCol) {
    var totalMerges = 0;
    var ar = anchorRow;
    var ac = anchorCol;
    var passes = 0;

    while (passes < 32) {
      passes++;
      var chainChanged = false;

      while (true) {
        var stepChanged = false;

        if (ar < rows - 1) {
          final here = grid[ar][ac];
          final below = grid[ar + 1][ac];
          if (here != 0 && here == below) {
            grid[ar + 1][ac] = here * 2;
            grid[ar][ac] = 0;
            ar++;
            totalMerges++;
            stepChanged = true;
            chainChanged = true;
          }
        }

        final value = grid[ar][ac];
        if (value != 0) {
          if (ac > 0 && grid[ar][ac - 1] == value) {
            grid[ar][ac] = value * 2;
            grid[ar][ac - 1] = 0;
            totalMerges++;
            stepChanged = true;
            chainChanged = true;
          } else if (ac < cols - 1 && grid[ar][ac + 1] == value) {
            grid[ar][ac] = value * 2;
            grid[ar][ac + 1] = 0;
            totalMerges++;
            stepChanged = true;
            chainChanged = true;
          }
        }

        if (!stepChanged) {
          break;
        }
      }

      final anchorValue = grid[ar][ac];
      applyGravity();
      if (anchorValue != 0) {
        ar = _rowAfterGravity(ac, anchorValue, preferredRow: ar);
      }

      if (!chainChanged) {
        break;
      }
    }

    return MergeResult(
      merges: totalMerges,
      highestTile: highestTileOnBoard(),
    );
  }

  int _rowAfterGravity(int col, int value, {required int preferredRow}) {
    final positions = <int>[];
    for (var r = 0; r < rows; r++) {
      if (grid[r][col] == value) {
        positions.add(r);
      }
    }
    if (positions.isEmpty) {
      return preferredRow.clamp(0, rows - 1);
    }
    if (positions.contains(preferredRow)) {
      return preferredRow;
    }
    return positions.last;
  }

  MergeResult _resolveMergesGlobal() {
    var totalMerges = 0;
    var changed = true;

    while (changed) {
      changed = false;
      applyGravity();

      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols - 1; c++) {
          final left = grid[r][c];
          final right = grid[r][c + 1];
          if (left != 0 && left == right) {
            grid[r][c] = left * 2;
            grid[r][c + 1] = 0;
            totalMerges++;
            changed = true;
          }
        }
      }

      for (var c = 0; c < cols; c++) {
        for (var r = rows - 2; r >= 0; r--) {
          final upper = grid[r][c];
          final lower = grid[r + 1][c];
          if (upper != 0 && upper == lower) {
            grid[r + 1][c] = upper * 2;
            grid[r][c] = 0;
            totalMerges++;
            changed = true;
          }
        }
      }
    }

    return MergeResult(
      merges: totalMerges,
      highestTile: highestTileOnBoard(),
    );
  }

  void applyGravity() {
    for (var c = 0; c < cols; c++) {
      final stack = <int>[];
      for (var r = rows - 1; r >= 0; r--) {
        final value = grid[r][c];
        if (value != 0) {
          stack.add(value);
        }
      }
      for (var r = rows - 1; r >= 0; r--) {
        final stackIndex = rows - 1 - r;
        grid[r][c] = stackIndex < stack.length ? stack[stackIndex] : 0;
      }
    }
  }

  int highestTileOnBoard() {
    var highest = 0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        highest = max(highest, grid[r][c]);
      }
    }
    return highest;
  }

  void clearBottomRow() {
    for (var c = 0; c < cols; c++) {
      grid[rows - 1][c] = 0;
    }
    applyGravity();
  }

  void placeStartBonus() {
    final col = cols ~/ 2;
    grid[rows - 1][col] = 4;
  }

  Map<String, Object?> toJson() => {
        'cols': cols,
        'rows': rows,
        'grid': grid,
        'activeRow': activeRow,
        'activeCol': activeCol,
        'activeValue': activeValue,
        'nextValue': nextValue,
      };

  factory Board.fromJson(Map<String, Object?> json) {
    final cols = json['cols'] as int? ?? baseCols;
    final rows = json['rows'] as int? ?? defaultRows;
    final rawGrid = json['grid'] as List<dynamic>?;
    return Board(
      cols: cols,
      rows: rows,
      grid: rawGrid
          ?.map(
            (row) => (row as List<dynamic>)
                .map((cell) => cell as int? ?? 0)
                .toList(),
          )
          .toList(),
      activeRow: json['activeRow'] as int?,
      activeCol: json['activeCol'] as int?,
      activeValue: json['activeValue'] as int?,
      nextValue: json['nextValue'] as int?,
    );
  }
}

class MergeResult {
  const MergeResult({this.merges = 0, this.highestTile = 0});

  final int merges;
  final int highestTile;
}

class BoardLayoutMetrics {
  const BoardLayoutMetrics({
    required this.cellSize,
    required this.boardWidth,
    required this.boardHeight,
    required this.stride,
  });

  final double cellSize;
  final double boardWidth;
  final double boardHeight;
  final double stride;
}
