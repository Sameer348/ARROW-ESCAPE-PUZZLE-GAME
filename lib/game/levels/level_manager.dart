import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/level_model.dart';
import '../../models/world_model.dart';
import 'daily_generator.dart';

/// Loads campaign levels from bundled JSON assets (offline) and caches them
/// per world.
class LevelManager {
  LevelManager({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<int, List<LevelModel>> _worlds = {};
  final Map<String, LevelModel> _daily = {};

  static String assetFor(int worldId) =>
      'assets/levels/world_${worldId.toString().padLeft(2, '0')}.json';

  Future<List<LevelModel>> loadWorld(int worldId) async {
    final cached = _worlds[worldId];
    if (cached != null) return cached;
    // Parsed levels are cached above, so skip the bundle's own string cache.
    final raw = await _bundle.loadString(assetFor(worldId), cache: false);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final levels = [
      for (final l in data['levels'] as List) LevelModel.fromJson(l as Map<String, dynamic>),
    ];
    _worlds[worldId] = levels;
    return levels;
  }

  Future<LevelModel> loadLevel(int levelId) async {
    if (levelId < 1 || levelId > kTotalLevels) {
      throw RangeError.range(levelId, 1, kTotalLevels, 'levelId');
    }
    final world = worldForLevel(levelId);
    final levels = await loadWorld(world.id);
    return levels[levelId - world.firstLevel];
  }

  /// Today's (or any date's) deterministic daily puzzle.
  LevelModel dailyFor(DateTime date) {
    final key = DailyGenerator.dateKey(date);
    return _daily.putIfAbsent(key, () => DailyGenerator.forDate(date));
  }
}
