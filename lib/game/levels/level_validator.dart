/// Validates level data with the real game engine. Pure Dart.
library;

import '../../models/arrow_model.dart';
import '../../models/game_state.dart';
import '../../models/level_model.dart';
import '../engine/collision_detector.dart';
import '../engine/puzzle_engine.dart';
import '../engine/puzzle_solver.dart';

class LevelValidator {
  const LevelValidator._();

  /// Returns a list of problems; empty means the level is valid.
  static List<String> validate(LevelModel level) {
    final errors = <String>[];
    if (level.width < 2 || level.height < 2 || level.width > 12 || level.height > 14) {
      errors.add('grid size ${level.width}x${level.height} out of range');
      return errors;
    }
    if (level.arrows.isEmpty) errors.add('no arrows');
    if (level.difficulty < 1 || level.difficulty > 10) {
      errors.add('difficulty ${level.difficulty} out of range');
    }

    // Ids must be 0..n-1 and unique.
    for (var i = 0; i < level.arrows.length; i++) {
      if (level.arrows[i].id != i) errors.add('arrow index $i has id ${level.arrows[i].id}');
    }

    // Bounds, lengths, overlaps.
    final detector = CollisionDetector(level.width, level.height);
    for (final a in level.arrows) {
      if (a.length < 1) errors.add('$a has invalid length');
      if (!ArrowDirection.values.contains(a.direction)) errors.add('$a bad direction');
      if (!a.cells.every(detector.inBounds)) {
        errors.add('$a is out of bounds');
        continue;
      }
      if (!detector.canPlace(a)) {
        errors.add('$a overlaps another arrow');
        continue;
      }
      detector.place(a);
    }
    if (errors.isNotEmpty) return errors;

    // The stored solution must be a permutation of all ids.
    final ids = level.arrows.map((a) => a.id).toSet();
    if (level.solution.length != ids.length || !level.solution.toSet().containsAll(ids)) {
      errors.add('solution is not a permutation of arrow ids');
      return errors;
    }
    if (level.par < level.arrows.length) errors.add('par below arrow count');

    // Replay the solution through the real engine.
    final engine = PuzzleEngine(level);
    for (final id in level.solution) {
      final result = engine.tap(id);
      if (result is! MoveEscaped) {
        errors.add('solution step $id did not escape ($result)');
        return errors;
      }
      engine.settle();
    }
    if (engine.phase != GamePhase.completed) errors.add('solution did not complete the level');
    if (engine.lives != engine.maxLives) errors.add('solution lost lives');

    // Independent check with the solver.
    if (PuzzleSolver.solve(level.width, level.height, level.arrows) == null) {
      errors.add('solver found no solution');
    }
    return errors;
  }
}
