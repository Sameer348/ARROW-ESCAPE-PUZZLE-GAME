// Generates and validates all campaign levels into assets/levels/.
//
// Usage: dart run tool/generate_levels.dart
//
// Output is deterministic: running it twice yields identical files.
import 'dart:convert';
import 'dart:io';

import 'package:arrowpuzzle/game/engine/puzzle_solver.dart';
import 'package:arrowpuzzle/game/levels/level_generator.dart';
import 'package:arrowpuzzle/game/levels/level_validator.dart';
import 'package:arrowpuzzle/models/world_model.dart';

void main() {
  var failures = 0;
  for (final world in kWorlds) {
    final levels = <Map<String, dynamic>>[];
    var arrows = 0, depth = 0, free = 0, minA = 999, maxA = 0;
    for (var id = world.firstLevel; id <= world.lastLevel; id++) {
      final level = LevelGenerator.generateCampaignLevel(id);
      final errors = LevelValidator.validate(level);
      if (errors.isNotEmpty) {
        failures++;
        stderr.writeln('Level $id invalid: $errors');
      }
      final n = level.arrows.length;
      arrows += n;
      minA = n < minA ? n : minA;
      maxA = n > maxA ? n : maxA;
      depth += PuzzleSolver.depth(level.width, level.height, level.arrows);
      free += PuzzleSolver.freeArrows(level.width, level.height, level.arrows).length;
      levels.add(level.toJson());
    }
    final file = File('assets/levels/world_${world.id.toString().padLeft(2, '0')}.json');
    file.writeAsStringSync(jsonEncode({'world': world.id, 'levels': levels}));
    stdout.writeln('World ${world.id.toString().padLeft(2)} ${world.name.padRight(12)} '
        'arrows avg ${(arrows / 100).toStringAsFixed(1)} ($minA-$maxA)  '
        'depth avg ${(depth / 100).toStringAsFixed(1)}  '
        'free-at-start avg ${(free / 100).toStringAsFixed(1)}');
  }
  if (failures > 0) {
    stderr.writeln('$failures invalid levels');
    exit(1);
  }
  stdout.writeln('All $kTotalLevels levels generated and validated.');
}
