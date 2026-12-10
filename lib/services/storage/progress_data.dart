import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../models/game_state.dart';
import '../../models/world_model.dart';

/// Everything the game saves locally about the player's progress.
/// No personal information is stored.
class ProgressData {
  ProgressData({
    this.highestUnlocked = 1,
    Map<int, int>? stars,
    Map<int, int>? bestScores,
    Map<int, int>? bestMoves,
    this.hints = AppConstants.startingHints,
    this.lastDailyKey,
    this.dailyStreak = 0,
    this.bestDailyStreak = 0,
    this.dailyCompletedTotal = 0,
    this.session,
  })  : stars = stars ?? {},
        bestScores = bestScores ?? {},
        bestMoves = bestMoves ?? {};

  /// Highest level the player may open (1..1000).
  int highestUnlocked;

  /// Best star rating per completed level id (1..3).
  final Map<int, int> stars;
  final Map<int, int> bestScores;
  final Map<int, int> bestMoves;
  int hints;

  /// Date key (`yyyy-mm-dd`) of the last completed daily puzzle.
  String? lastDailyKey;
  int dailyStreak;
  int bestDailyStreak;
  int dailyCompletedTotal;

  /// In-progress campaign level, used by Continue.
  EngineSnapshot? session;

  int get completedCount => stars.length;
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  bool isCompleted(int levelId) => stars.containsKey(levelId);
  bool isUnlocked(int levelId) => levelId >= 1 && levelId <= highestUnlocked;

  int completedInWorld(WorldModel w) =>
      stars.keys.where((id) => w.containsLevel(id)).length;
  int starsInWorld(WorldModel w) => stars.entries
      .where((e) => w.containsLevel(e.key))
      .fold(0, (a, e) => a + e.value);

  /// Next level to play: the first uncompleted unlocked level.
  int get nextLevel {
    for (var id = 1; id <= highestUnlocked; id++) {
      if (!isCompleted(id)) return id;
    }
    return highestUnlocked.clamp(1, kTotalLevels);
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'unlocked': highestUnlocked,
        'stars': _encode(stars),
        'scores': _encode(bestScores),
        'moves': _encode(bestMoves),
        'hints': hints,
        'dailyLast': lastDailyKey,
        'dailyStreak': dailyStreak,
        'dailyBest': bestDailyStreak,
        'dailyTotal': dailyCompletedTotal,
        'session': session?.toJson(),
      };

  static Map<String, int> _encode(Map<int, int> m) =>
      {for (final e in m.entries) e.key.toString(): e.value};

  static Map<int, int> _decode(Object? raw, {int min = 0, int max = 1 << 30}) {
    final out = <int, int>{};
    if (raw is! Map) return out;
    raw.forEach((k, v) {
      final id = int.tryParse(k.toString());
      if (id == null || id < 1 || id > kTotalLevels || v is! int) return;
      out[id] = v.clamp(min, max);
    });
    return out;
  }

  static int _int(Object? v, int fallback, int min, int max) =>
      v is int ? v.clamp(min, max) : fallback;

  /// Parses saved data, repairing anything missing or out of range.
  /// Never throws: corrupted data falls back to defaults field by field.
  factory ProgressData.fromJson(Object? json) {
    if (json is! Map) return ProgressData();
    final stars = _decode(json['stars'], min: 1, max: 3);
    final maxCompleted = stars.keys.fold(0, (a, b) => a > b ? a : b);
    var unlocked = _int(json['unlocked'], 1, 1, kTotalLevels);
    // Completing a level always unlocks the next one.
    if (unlocked < maxCompleted + 1) unlocked = (maxCompleted + 1).clamp(1, kTotalLevels);
    final daily = json['dailyLast'];
    final streak = _int(json['dailyStreak'], 0, 0, 100000);
    return ProgressData(
      highestUnlocked: unlocked,
      stars: stars,
      bestScores: _decode(json['scores']),
      bestMoves: _decode(json['moves'], min: 1),
      hints: _int(json['hints'], AppConstants.startingHints, 0, AppConstants.maxHints),
      lastDailyKey: daily is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(daily) ? daily : null,
      dailyStreak: streak,
      bestDailyStreak: _int(json['dailyBest'], 0, 0, 100000).clamp(streak, 100000),
      dailyCompletedTotal: _int(json['dailyTotal'], 0, 0, 100000),
      session: EngineSnapshot.tryParse(json['session']),
    );
  }
}

/// Player preferences.
class SettingsData {
  SettingsData({
    this.sound = true,
    this.music = true,
    this.haptics = true,
    this.themeMode = ThemeMode.system,
    this.tutorialSeen = false,
  });

  bool sound;
  bool music;
  bool haptics;
  ThemeMode themeMode;
  bool tutorialSeen;

  Map<String, dynamic> toJson() => {
        'sound': sound,
        'music': music,
        'haptics': haptics,
        'theme': themeMode.name,
        'tutorial': tutorialSeen,
      };

  factory SettingsData.fromJson(Object? json) {
    if (json is! Map) return SettingsData();
    bool b(Object? v, bool d) => v is bool ? v : d;
    return SettingsData(
      sound: b(json['sound'], true),
      music: b(json['music'], true),
      haptics: b(json['haptics'], true),
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['theme'],
        orElse: () => ThemeMode.system,
      ),
      tutorialSeen: b(json['tutorial'], false),
    );
  }
}
