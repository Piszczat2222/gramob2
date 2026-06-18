import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'board.dart';
import 'game_state.dart';
import 'number_format.dart';
import 'tile_theme.dart';

/// Grid-based game board with discrete fall steps and swipe controls.
class AnimatedGameBoard extends StatefulWidget {
  const AnimatedGameBoard({
    super.key,
    required this.state,
    required this.onStatsChanged,
    required this.onLocked,
    required this.onMerge,
  });

  final GameState state;
  final VoidCallback onStatsChanged;
  final VoidCallback onLocked;
  final void Function(int combo) onMerge;

  @override
  State<AnimatedGameBoard> createState() => AnimatedGameBoardState();
}

class AnimatedGameBoardState extends State<AnimatedGameBoard> {
  static const _gap = 2.0;
  static const _tapSlop = 12.0;
  static const _swipeThreshold = 40.0;

  Timer? _fallTimer;
  int? _activePointer;
  Offset? _pointerDownPosition;
  bool _swipeConsumed = false;

  double _boardLeft = 0;
  double _boardTop = 0;
  double _stride = 42;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && !Platform.environment.containsKey('FLUTTER_TEST')) {
      _startFallTimer();
    }
  }

  @override
  void dispose() {
    _fallTimer?.cancel();
    super.dispose();
  }

  void _startFallTimer() {
    _fallTimer?.cancel();
    _fallTimer = Timer.periodic(
      Duration(milliseconds: widget.state.fallIntervalMs),
      (_) => _tickFall(),
    );
  }

  void moveLeft() {
    if (widget.state.moveLeft()) {
      setState(() {});
    }
  }

  void moveRight() {
    if (widget.state.moveRight()) {
      setState(() {});
    }
  }

  void _handleSwipe(Offset currentPosition) {
    final downPosition = _pointerDownPosition;
    if (downPosition == null || _swipeConsumed) {
      return;
    }
    final horizontalDelta = currentPosition.dx - downPosition.dx;
    if (horizontalDelta.abs() < _swipeThreshold) {
      return;
    }
    if (horizontalDelta < 0) {
      moveLeft();
    } else {
      moveRight();
    }
    _swipeConsumed = true;
  }

  void _onPointerDown(PointerDownEvent event) {
    _activePointer = event.pointer;
    _pointerDownPosition = event.localPosition;
    _swipeConsumed = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    _handleSwipe(event.localPosition);
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_activePointer != event.pointer) {
      return;
    }
    final down = _pointerDownPosition;
    _activePointer = null;
    _pointerDownPosition = null;
    final swipeConsumed = _swipeConsumed;
    _swipeConsumed = false;
    if (down == null) {
      return;
    }
    final moved = (event.localPosition - down).distance;
    if (moved < _tapSlop && !swipeConsumed) {
      hardDrop();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (_activePointer == event.pointer) {
      _activePointer = null;
      _pointerDownPosition = null;
      _swipeConsumed = false;
    }
  }

  void hardDrop() {
    if (widget.state.runGameOver || !widget.state.board.hasActivePiece) {
      return;
    }
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    final beforeMerges = widget.state.totalMerges;
    widget.state.hardDrop(now);
    if (widget.state.totalMerges > beforeMerges) {
      widget.onMerge(widget.state.comboCount);
    }
    HapticFeedback.mediumImpact();
    widget.onLocked();
    widget.onStatsChanged();
    setState(() {});
  }

  void _tickFall() {
    if (!mounted) {
      return;
    }
    final board = widget.state.board;
    if (widget.state.runGameOver || !board.hasActivePiece) {
      return;
    }

    final now = DateTime.now();
    final beforeMerges = widget.state.totalMerges;
    final moved = widget.state.tickFall(now);
    if (!moved) {
      if (widget.state.totalMerges > beforeMerges) {
        widget.onMerge(widget.state.comboCount);
      }
      HapticFeedback.mediumImpact();
      widget.onLocked();
      widget.onStatsChanged();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cols = widget.state.board.cols;
    final rows = Board.defaultRows;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availW = constraints.maxWidth;
        final availH = constraints.maxHeight;
        final metrics = Board.layoutMetrics(
          availW: availW,
          availH: availH.clamp(120.0, availH),
          cols: cols,
          rows: rows,
          gap: _gap,
        );
        final cellSize = metrics.cellSize;
        _stride = metrics.stride;
        final boardW = metrics.boardWidth;
        final boardH = metrics.boardHeight;
        _boardLeft = (availW - boardW) / 2;
        _boardTop = (availH - boardH) / 2;

        final board = widget.state.board;

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: SizedBox(
            width: availW,
            height: availH,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(availW, availH),
                painter: _BoardPainter(
                  board: board,
                  cellSize: cellSize,
                  stride: _stride,
                  gap: _gap,
                  boardLeft: _boardLeft,
                  boardTop: _boardTop,
                  boardW: boardW,
                  boardH: boardH,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.cellSize,
    required this.stride,
    required this.gap,
    required this.boardLeft,
    required this.boardTop,
    required this.boardW,
    required this.boardH,
  });

  final Board board;
  final double cellSize;
  final double stride;
  final double gap;
  final double boardLeft;
  final double boardTop;
  final double boardW;
  final double boardH;

  @override
  void paint(Canvas canvas, Size size) {
    final boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(boardLeft, boardTop, boardW, boardH),
      const Radius.circular(10),
    );
    final boardPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(boardLeft, boardTop),
        Offset(boardLeft, boardTop + boardH),
        const [Color(0xFF161B22), Color(0xFF0D1117)],
      );
    canvas.drawRRect(boardRect, boardPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF30363D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(boardRect, borderPaint);

    final originX = boardLeft + gap;
    final originY = boardTop + gap;
    final activeRow = board.activeRow;
    final activeCol = board.activeCol;
    final activeValue = board.activeValue;

    for (var r = 0; r < board.rows; r++) {
      for (var c = 0; c < board.cols; c++) {
        if (activeRow == r && activeCol == c && activeValue != null) {
          continue;
        }
        _paintTile(
          canvas,
          originX + c * stride,
          originY + r * stride,
          board.grid[r][c],
        );
      }
    }

    if (activeValue != null && activeRow != null && activeCol != null) {
      _paintTile(
        canvas,
        originX + activeCol * stride,
        originY + activeRow * stride,
        activeValue,
        isActive: true,
      );
    }
  }

  void _paintTile(
    Canvas canvas,
    double x,
    double y,
    int value, {
    bool isActive = false,
  }) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, cellSize, cellSize),
      const Radius.circular(4),
    );

    final fillPaint = Paint()..color = tileColor(value);
    canvas.drawRRect(rect, fillPaint);

    if (isActive) {
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRRect(rect, borderPaint);
    }

    if (value == 0 && !isActive) {
      return;
    }

    final text = formatTile(value);
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: cellSize * 0.38,
          color: tileTextColor(value),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: cellSize);

    textPainter.paint(
      canvas,
      Offset(
        x + (cellSize - textPainter.width) / 2,
        y + (cellSize - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
