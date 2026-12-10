import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/theme/app_theme.dart';
import '../../features/gameplay/game_controller.dart';
import '../../models/game_state.dart';
import '../input/arrow_input_handler.dart';
import 'arrow_painter.dart';
import 'board_animations.dart';

/// The interactive puzzle board. Scales to the available space, accepts
/// taps only inside the grid, and animates engine results.
class PuzzleBoard extends StatefulWidget {
  const PuzzleBoard({super.key, required this.controller});

  final GameController controller;

  @override
  State<PuzzleBoard> createState() => _PuzzleBoardState();
}

class _PuzzleBoardState extends State<PuzzleBoard> with SingleTickerProviderStateMixin {
  final BoardAnimations _anim = BoardAnimations();
  late final Ticker _ticker;
  StreamSubscription<BoardEffect>? _sub;
  Duration _last = Duration.zero;

  GameController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _anim.onMoveFinished = _c.animationDone;
    _sub = _c.effects.listen(_onEffect);
    _anim.startIntro();
    _ensureTicking();
  }

  void _onEffect(BoardEffect e) {
    switch (e) {
      case ExitEffect(:final arrow, :final distance):
        _anim.addExit(arrow, distance);
      case BlockedEffect(:final arrow, :final blockerId, :final freeSteps):
        _anim.setBlocked(arrow, blockerId, freeSteps);
      case HintEffect(:final arrowId):
        _anim.setHint(arrowId);
      case RestoreEffect(:final arrowIds, :final fullReset):
        if (fullReset) {
          _anim.startIntro();
        } else {
          _anim.restore(arrowIds);
        }
    }
    _ensureTicking();
  }

  void _ensureTicking() {
    if (!_ticker.isActive && !_anim.isIdle) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    // Clamp the step so a paused/muted ticker doesn't make animations jump.
    final dtMs = (elapsed - _last).inMicroseconds / 1000.0;
    _last = elapsed;
    final dt = dtMs.clamp(0.0, 34.0) / 1000.0;
    _anim.tick(dt);
    if (_anim.isIdle) _ticker.stop();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ticker.dispose();
    _anim.onMoveFinished = null;
    _anim.dispose();
    super.dispose();
  }

  void _handleTap(TapDownDetails d, ArrowInputHandler input) {
    if (_c.phase != GamePhase.ready) return;
    final id = input.arrowAt(d.localPosition);
    if (id != null) _c.tapArrow(id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;
    final level = _c.level;
    return LayoutBuilder(builder: (context, constraints) {
      const padding = 8.0;
      final cell = math.min(
        (constraints.maxWidth - padding * 2) / level.width,
        (constraints.maxHeight - padding * 2) / level.height,
      ).clamp(8.0, 72.0);
      final boardSize = Size(cell * level.width, cell * level.height);
      final input = ArrowInputHandler(
        width: level.width,
        height: level.height,
        cellSize: cell,
        lookup: _c.engine.arrowAt,
      );
      return Center(
        child: Container(
          padding: const EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: colors.board,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.boardBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Semantics(
            label: 'Puzzle board, ${_c.engine.remainingArrows} arrows left',
            child: GestureDetector(
              key: const ValueKey('puzzle-board'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _handleTap(d, input),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: boardSize,
                  painter: BoardPainter(
                    width: level.width,
                    height: level.height,
                    cell: cell,
                    arrows: () => _c.engine.activeArrows,
                    colors: colors,
                    anim: _anim,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
