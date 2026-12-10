import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../game/levels/daily_generator.dart';
import '../game/levels/level_manager.dart';
import '../models/game_state.dart';
import '../models/world_model.dart';
import '../services/audio/audio_service.dart';
import '../services/haptics/haptics_service.dart';
import '../services/storage/progress_data.dart';
import '../services/storage/storage_service.dart';

/// Result of recording a finished level, shown on the completion screen.
class CompletionReward {
  const CompletionReward({
    required this.stars,
    required this.score,
    required this.bestScore,
    required this.isNewBest,
    required this.hintsEarned,
    required this.firstCompletion,
    this.dailyStreak,
  });

  final int stars;
  final int score;
  final int bestScore;
  final bool isNewBest;
  final int hintsEarned;
  final bool firstCompletion;
  final int? dailyStreak;
}

/// App-wide state: progress, settings and shared services.
class AppController extends ChangeNotifier {
  AppController({
    required this.storage,
    required this.levels,
    AudioService? audio,
    HapticsService? haptics,
    DateTime Function()? clock,
  })  : audio = audio ?? AudioService(),
        haptics = haptics ?? HapticsService(),
        _clock = clock ?? DateTime.now {
    progress = storage.loadProgress();
    settings = storage.loadSettings();
    _applySettings();
  }

  final StorageService storage;
  final LevelManager levels;
  final AudioService audio;
  final HapticsService haptics;
  final DateTime Function() _clock;

  late ProgressData progress;
  late SettingsData settings;

  DateTime now() => _clock();

  // ---------------------------------------------------------------- settings

  void _applySettings() {
    audio.configure(sound: settings.sound, music: settings.music);
    haptics.enabled = settings.haptics;
  }

  Future<void> updateSettings(void Function(SettingsData s) change) async {
    change(settings);
    _applySettings();
    notifyListeners();
    await storage.saveSettings(settings);
  }

  // ---------------------------------------------------------------- scoring

  /// Stars equal lives left (3 lives = 3 stars).
  static int starsFor(int livesLeft) => livesLeft.clamp(1, 3);

  /// Score rewards clearing arrows and keeping lives; hints and undos cost
  /// a little. Never negative.
  static int scoreFor({
    required int arrows,
    required int livesLeft,
    required int hintsUsed,
    required int undosUsed,
  }) {
    final raw = arrows * 100 + livesLeft * 250 - hintsUsed * 150 - undosUsed * 50;
    return raw < arrows * 20 ? arrows * 20 : raw;
  }

  // ---------------------------------------------------------------- progress

  /// Records a finished campaign level and unlocks the next one.
  Future<CompletionReward> completeLevel({
    required int levelId,
    required int arrows,
    required int livesLeft,
    required int moves,
    required int hintsUsed,
    required int undosUsed,
  }) async {
    final stars = starsFor(livesLeft);
    final score = scoreFor(
        arrows: arrows, livesLeft: livesLeft, hintsUsed: hintsUsed, undosUsed: undosUsed);
    final first = !progress.isCompleted(levelId);
    final previousBest = progress.bestScores[levelId] ?? 0;

    progress.stars[levelId] = stars > (progress.stars[levelId] ?? 0) ? stars : progress.stars[levelId]!;
    if (score > previousBest) progress.bestScores[levelId] = score;
    final prevMoves = progress.bestMoves[levelId];
    if (prevMoves == null || moves < prevMoves) progress.bestMoves[levelId] = moves;
    if (levelId >= progress.highestUnlocked && levelId < kTotalLevels) {
      progress.highestUnlocked = levelId + 1;
    }
    var hintsEarned = 0;
    if (first && progress.completedCount % 5 == 0) {
      hintsEarned = AppConstants.hintsPerFiveLevels;
      _addHints(hintsEarned);
    }
    if (progress.session?.levelId == levelId) progress.session = null;
    notifyListeners();
    await storage.saveProgress(progress);
    return CompletionReward(
      stars: stars,
      score: score,
      bestScore: score > previousBest ? score : previousBest,
      isNewBest: score > previousBest,
      hintsEarned: hintsEarned,
      firstCompletion: first,
    );
  }

  // ---------------------------------------------------------------- daily

  String get todayKey => DailyGenerator.dateKey(now());

  String get _yesterdayKey {
    final n = now();
    return DailyGenerator.dateKey(DateTime(n.year, n.month, n.day - 1));
  }

  bool get dailyDoneToday => progress.lastDailyKey == todayKey;

  /// Streak still alive (completed today or yesterday), else 0.
  int get currentDailyStreak {
    final last = progress.lastDailyKey;
    if (last == todayKey || last == _yesterdayKey) return progress.dailyStreak;
    return 0;
  }

  /// Records today's daily puzzle. Rewards are given once per date.
  Future<CompletionReward> completeDaily({
    required String dateKey,
    required int arrows,
    required int livesLeft,
    required int hintsUsed,
    required int undosUsed,
  }) async {
    final stars = starsFor(livesLeft);
    final score = scoreFor(
        arrows: arrows, livesLeft: livesLeft, hintsUsed: hintsUsed, undosUsed: undosUsed);
    final alreadyDone = progress.lastDailyKey == dateKey;
    var hintsEarned = 0;
    if (!alreadyDone && dateKey == todayKey) {
      progress.dailyStreak =
          progress.lastDailyKey == _yesterdayKey ? progress.dailyStreak + 1 : 1;
      if (progress.dailyStreak > progress.bestDailyStreak) {
        progress.bestDailyStreak = progress.dailyStreak;
      }
      progress.lastDailyKey = dateKey;
      progress.dailyCompletedTotal++;
      hintsEarned = AppConstants.dailyHintReward;
      _addHints(hintsEarned);
      notifyListeners();
      await storage.saveProgress(progress);
    }
    return CompletionReward(
      stars: stars,
      score: score,
      bestScore: score,
      isNewBest: false,
      hintsEarned: hintsEarned,
      firstCompletion: !alreadyDone,
      dailyStreak: currentDailyStreak,
    );
  }

  // ---------------------------------------------------------------- hints

  void _addHints(int n) =>
      progress.hints = (progress.hints + n).clamp(0, AppConstants.maxHints);

  bool get hasHints => progress.hints > 0;

  /// Spends one hint. Returns false when none are left.
  Future<bool> spendHint() async {
    if (progress.hints <= 0) return false;
    progress.hints--;
    notifyListeners();
    await storage.saveProgress(progress);
    return true;
  }

  // ---------------------------------------------------------------- session

  Future<void> saveSession(EngineSnapshot? snapshot) async {
    progress.session = snapshot;
    await storage.saveProgress(progress);
    notifyListeners();
  }

  /// Wipes all progress (settings are kept).
  Future<void> resetProgress() async {
    progress = ProgressData();
    await storage.clearProgress();
    await storage.saveProgress(progress);
    notifyListeners();
  }
}

/// Makes the [AppController] available to the widget tree.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child})
      : super(notifier: controller);

  /// Subscribes to changes.
  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads without subscribing (for callbacks).
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
