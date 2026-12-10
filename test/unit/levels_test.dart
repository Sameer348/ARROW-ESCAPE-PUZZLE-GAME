import 'dart:convert';
import 'dart:io';

import 'package:arrowpuzzle/game/engine/puzzle_engine.dart';
import 'package:arrowpuzzle/game/engine/puzzle_solver.dart';
import 'package:arrowpuzzle/game/levels/daily_generator.dart';
import 'package:arrowpuzzle/game/levels/level_generator.dart';
import 'package:arrowpuzzle/game/levels/level_validator.dart';
import 'package:arrowpuzzle/models/arrow_model.dart';
import 'package:arrowpuzzle/models/game_state.dart';
import 'package:arrowpuzzle/models/level_model.dart';
import 'package:arrowpuzzle/models/world_model.dart';
import 'package:flutter_test/flutter_test.dart';

List<LevelModel> loadAllLevels() {
  final levels = <LevelModel>[];
  for (final world in kWorlds) {
    final f = File('assets/levels/world_${world.id.toString().padLeft(2, '0')}.json');
    final data = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    expect(data['world'], world.id);
    for (final l in data['levels'] as List) {
      levels.add(LevelModel.fromJson(l as Map<String, dynamic>));
    }
  }
  return levels;
}

void main() {
  late List<LevelModel> all;
  setUpAll(() => all = loadAllLevels());

  test('1000 levels, 10 worlds x 100, sequential ids', () {
    expect(all.length, kTotalLevels);
    for (var i = 0; i < all.length; i++) {
      expect(all[i].id, i + 1);
      expect(all[i].worldId, worldForLevel(i + 1).id);
    }
  });

  test('every level passes validation with the real engine', () {
    final failures = <int, List<String>>{};
    for (final l in all) {
      final errors = LevelValidator.validate(l);
      if (errors.isNotEmpty) failures[l.id] = errors;
    }
    expect(failures, isEmpty);
  });

  test('every level is solvable by playing taps from the solver order', () {
    for (final l in all) {
      final engine = PuzzleEngine(l);
      final order = PuzzleSolver.solve(l.width, l.height, l.arrows)!;
      for (final id in order) {
        expect(engine.tap(id), isA<MoveEscaped>(), reason: 'level ${l.id}');
        engine.settle();
      }
      expect(engine.phase, GamePhase.completed, reason: 'level ${l.id}');
    }
  });

  test('assets match the deterministic generator', () {
    for (final id in [1, 2, 150, 499, 777, 1000]) {
      final generated = LevelGenerator.generateCampaignLevel(id);
      expect(jsonEncode(generated.toJson()), jsonEncode(all[id - 1].toJson()), reason: 'level $id');
    }
  });

  test('difficulty grows across worlds', () {
    double avgArrows(int world) {
      final ls = all.where((l) => l.worldId == world);
      return ls.map((l) => l.arrows.length).reduce((a, b) => a + b) / ls.length;
    }

    for (var w = 2; w <= kWorldCount; w++) {
      expect(avgArrows(w), greaterThan(avgArrows(w - 1)), reason: 'world $w');
    }
  });

  test('validator rejects broken levels', () {
    final good = all.first;
    final overlapping = LevelModel(
      id: 1, worldId: 1, width: 4, height: 4, difficulty: 1, par: 2, solution: const [0, 1],
      arrows: const [
        ArrowModel(id: 0, head: GridPos(1, 1), direction: ArrowDirection.up, length: 1),
        ArrowModel(id: 1, head: GridPos(1, 1), direction: ArrowDirection.left, length: 1),
      ],
    );
    expect(LevelValidator.validate(overlapping), isNotEmpty);
    final outOfBounds = LevelModel(
      id: 1, worldId: 1, width: 4, height: 4, difficulty: 1, par: 1, solution: const [0],
      arrows: const [ArrowModel(id: 0, head: GridPos(0, 0), direction: ArrowDirection.right, length: 2)],
    );
    expect(LevelValidator.validate(outOfBounds), isNotEmpty);
    final deadlock = LevelModel(
      id: 1, worldId: 1, width: 4, height: 2, difficulty: 1, par: 2, solution: const [0, 1],
      arrows: const [
        ArrowModel(id: 0, head: GridPos(1, 0), direction: ArrowDirection.right, length: 1),
        ArrowModel(id: 1, head: GridPos(2, 0), direction: ArrowDirection.left, length: 1),
      ],
    );
    expect(LevelValidator.validate(deadlock), isNotEmpty);
    final badSolution = LevelModel(
      id: good.id, worldId: good.worldId, width: good.width, height: good.height,
      difficulty: good.difficulty, par: good.par, arrows: good.arrows,
      solution: good.solution.sublist(1),
    );
    expect(LevelValidator.validate(badSolution), isNotEmpty);
  });

  group('Daily puzzle', () {
    test('same date -> same puzzle, different date -> different puzzle', () {
      final d = DateTime(2026, 12, 10, 8);
      final a = DailyGenerator.forDate(d);
      final b = DailyGenerator.forDate(DateTime(2026, 12, 10, 23, 59));
      final c = DailyGenerator.forDate(DateTime(2026, 12, 11));
      expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
      expect(jsonEncode(a.toJson()), isNot(jsonEncode(c.toJson())));
      expect(a.dailyKey, '2026-12-10');
    });

    test('a year of daily puzzles are all valid', () {
      var day = DateTime(2027, 1, 1);
      for (var i = 0; i < 366; i++) {
        final l = DailyGenerator.forDate(day);
        expect(LevelValidator.validate(l), isEmpty, reason: DailyGenerator.dateKey(day));
        day = DateTime(day.year, day.month, day.day + 1);
      }
    });
  });
}
