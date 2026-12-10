/// Offline daily puzzle: one deterministic level per local calendar date.
library;

import '../../core/utils/seeded_random.dart';
import '../../models/level_model.dart';
import 'level_generator.dart';
import 'level_validator.dart';

class DailyGenerator {
  const DailyGenerator._();

  /// Level id used for daily puzzles (never collides with campaign ids).
  static const int dailyLevelId = 0;

  /// `yyyy-mm-dd` for the local calendar date of [date].
  static String dateKey(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  /// Seed derived only from the date, so every device agrees.
  static int seedFor(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

  /// Generates and validates the puzzle for [date]. Weekdays ramp up in
  /// difficulty (Monday easier, Sunday harder).
  static LevelModel forDate(DateTime date) {
    final key = dateKey(date);
    final weekdayBoost = date.weekday - 1; // 0..6
    LevelModel? fallback;
    for (var attempt = 0; attempt < 20; attempt++) {
      final rng = SeededRandom(seedFor(date) * 31 + attempt);
      final params = GenParams(
        width: 7 + (weekdayBoost >= 4 ? 1 : 0),
        height: 9 + (weekdayBoost >= 2 ? 1 : 0),
        targetArrows: 14 + weekdayBoost * 2,
        minLength: 1,
        maxLength: 4,
        blockBias: 2.0 + weekdayBoost * 0.3,
        candidates: 8,
      );
      final level = LevelGenerator.generate(
        id: dailyLevelId,
        worldId: 0,
        difficulty: 4 + weekdayBoost ~/ 2,
        params: params,
        rng: rng,
        dailyKey: key,
      );
      if (LevelValidator.validate(level).isNotEmpty) continue;
      if (level.arrows.length >= params.targetArrows * 0.9) return level;
      if (fallback == null || level.arrows.length > fallback.arrows.length) fallback = level;
    }
    // Reverse construction always yields a valid level; the loop above only
    // looks for one that reaches the target size.
    if (fallback != null) return fallback;
    throw StateError('Could not build a valid daily puzzle for $key');
  }
}
