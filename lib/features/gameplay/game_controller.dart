import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/app_controller.dart';
import '../../game/engine/puzzle_engine.dart';
import '../../models/arrow_model.dart';
import '../../models/game_state.dart';
import '../../models/level_model.dart';
import '../../services/audio/audio_service.dart';

/// Visual effects the board should play. The engine has already applied
/// the rule change; effects are purely presentational.
sealed class BoardEffect {
  const BoardEffect();
}

class ExitEffect extends BoardEffect {
  const ExitEffect(this.arrow, this.distance);
  final ArrowModel arrow;
  final int distance;
}

class BlockedEffect extends BoardEffect {
  const BlockedEffect(this.arrow, this.blockerId, this.freeSteps);
  final ArrowModel arrow;
  final int blockerId;
  final int freeSteps;
}

class HintEffect extends BoardEffect {
  const HintEffect(this.arrowId);
  final int? arrowId;
}

/// Arrows that re-appear (undo) or the whole board re-entering (restart).
class RestoreEffect extends BoardEffect {
  const RestoreEffect(this.arrowIds, {this.fullReset = false});
  final List<int> arrowIds;
  final bool fullReset;
}

enum HintOutcome { shown, noneLeft, unavailable }

/// Connects the pure [PuzzleEngine] to app services (audio, haptics,
/// saving) and to the board's animations.
class GameController extends ChangeNotifier {
  GameController({required this.level, required this.app, EngineSnapshot? resumeFrom})
      : engine = PuzzleEngine(level) {
    if (resumeFrom != null) engine.restore(resumeFrom);
  }

  final LevelModel level;
  final AppController app;
  final PuzzleEngine engine;

  final StreamController<BoardEffect> _effects = StreamController.broadcast();
  Stream<BoardEffect> get effects => _effects.stream;

  int? _hintedArrow;
  int? get hintedArrow => _hintedArrow;

  CompletionReward? _reward;
  CompletionReward? get reward => _reward;

  bool _disposed = false;

  GamePhase get phase => engine.phase;
  bool get isDaily => level.isDaily;

  void _emit(BoardEffect e) {
    if (!_effects.isClosed) _effects.add(e);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // ------------------------------------------------------------------ input

  void tapCell(GridPos cell) {
    final id = engine.arrowAt(cell);
    if (id != null) tapArrow(id);
  }

  void tapArrow(int id) {
    final arrow = engine.arrowById(id);
    final result = engine.tap(id);
    switch (result) {
      case MoveEscaped(:final distance):
        if (_hintedArrow == id) {
          _hintedArrow = null;
          _emit(const HintEffect(null));
        }
        app.audio.play(Sfx.exit);
        app.haptics.light();
        _emit(ExitEffect(arrow!, distance));
      case MoveBlocked(:final blockerId, :final freeSteps):
        app.audio.play(Sfx.blocked);
        app.haptics.heavy();
        _emit(BlockedEffect(arrow!, blockerId, freeSteps));
      case MoveRejected():
        return;
    }
    _notify();
  }

  /// Called by the board when the current move animation finishes.
  Future<void> animationDone() async {
    engine.settle();
    _notify();
    switch (engine.phase) {
      case GamePhase.completed:
        await _onCompleted();
      case GamePhase.failed:
        app.audio.play(Sfx.gameOver);
        app.haptics.heavy();
        if (!isDaily) await app.saveSession(null);
      case GamePhase.ready:
        if (!isDaily) await app.saveSession(engine.snapshot());
      default:
        break;
    }
    _notify();
  }

  Future<void> _onCompleted() async {
    app.audio.play(Sfx.complete);
    app.haptics.medium();
    if (isDaily) {
      _reward = await app.completeDaily(
        dateKey: level.dailyKey!,
        arrows: engine.totalArrows,
        livesLeft: engine.lives,
        hintsUsed: engine.hintsUsed,
        undosUsed: engine.undosUsed,
      );
    } else {
      _reward = await app.completeLevel(
        levelId: level.id,
        arrows: engine.totalArrows,
        livesLeft: engine.lives,
        moves: engine.moves,
        hintsUsed: engine.hintsUsed,
        undosUsed: engine.undosUsed,
      );
    }
  }

  // ------------------------------------------------------------------ tools

  Future<HintOutcome> useHint() async {
    if (engine.phase != GamePhase.ready) return HintOutcome.unavailable;
    if (_hintedArrow != null) return HintOutcome.shown; // already showing one
    if (!app.hasHints) return HintOutcome.noneLeft;
    final id = engine.hint();
    if (id == null) return HintOutcome.unavailable;
    await app.spendHint();
    _hintedArrow = id;
    app.audio.play(Sfx.hint);
    app.haptics.selection();
    _emit(HintEffect(id));
    _notify();
    return HintOutcome.shown;
  }

  bool undo() {
    final before = engine.activeArrows.map((a) => a.id).toSet();
    if (!engine.undo()) return false;
    final restored = [
      for (final a in engine.activeArrows) if (!before.contains(a.id)) a.id,
    ];
    app.audio.play(Sfx.undo);
    app.haptics.selection();
    _emit(RestoreEffect(restored));
    if (!isDaily) app.saveSession(engine.snapshot());
    _notify();
    return true;
  }

  void restart() {
    engine.restart();
    _hintedArrow = null;
    _reward = null;
    _emit(const HintEffect(null));
    _emit(RestoreEffect([for (final a in level.arrows) a.id], fullReset: true));
    app.audio.play(Sfx.click);
    if (!isDaily) app.saveSession(null);
    _notify();
  }

  void pause() {
    engine.pause();
    _notify();
  }

  void resume() {
    engine.resume();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _effects.close();
    super.dispose();
  }
}
