import 'dart:convert';

import 'package:arrowpuzzle/app/app_controller.dart';
import 'package:arrowpuzzle/core/constants/app_constants.dart';
import 'package:arrowpuzzle/features/gameplay/game_controller.dart';
import 'package:arrowpuzzle/models/game_state.dart';
import 'package:arrowpuzzle/services/storage/progress_data.dart';
import 'package:arrowpuzzle/services/storage/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Progress & level progression', () {
    test('only level 1 is unlocked at start', () async {
      final app = await makeApp();
      expect(app.progress.highestUnlocked, 1);
      expect(app.progress.isUnlocked(1), isTrue);
      expect(app.progress.isUnlocked(2), isFalse);
      expect(app.progress.hints, AppConstants.startingHints);
    });

    test('completing a level unlocks the next and saves stars', () async {
      final app = await makeApp();
      final r = await app.completeLevel(
          levelId: 1, arrows: 5, livesLeft: 2, moves: 6, hintsUsed: 0, undosUsed: 0);
      expect(r.stars, 2);
      expect(r.firstCompletion, isTrue);
      expect(app.progress.highestUnlocked, 2);
      expect(app.progress.stars[1], 2);
      expect(app.progress.nextLevel, 2);

      // Replaying with a better result improves stars, never lowers them.
      await app.completeLevel(levelId: 1, arrows: 5, livesLeft: 3, moves: 5, hintsUsed: 0, undosUsed: 0);
      expect(app.progress.stars[1], 3);
      await app.completeLevel(levelId: 1, arrows: 5, livesLeft: 1, moves: 9, hintsUsed: 0, undosUsed: 0);
      expect(app.progress.stars[1], 3);
      expect(app.progress.bestMoves[1], 5);
    });

    test('every fifth new completion earns a hint', () async {
      final app = await makeApp();
      for (var id = 1; id <= 5; id++) {
        final r = await app.completeLevel(
            levelId: id, arrows: 5, livesLeft: 3, moves: 5, hintsUsed: 0, undosUsed: 0);
        expect(r.hintsEarned, id == 5 ? 1 : 0);
      }
      expect(app.progress.hints, AppConstants.startingHints + 1);
    });

    test('progress persists and restores', () async {
      final app = await makeApp();
      await app.completeLevel(levelId: 1, arrows: 5, livesLeft: 3, moves: 5, hintsUsed: 0, undosUsed: 0);
      await app.spendHint();
      final again = AppController(storage: app.storage, levels: app.levels);
      expect(again.progress.highestUnlocked, 2);
      expect(again.progress.stars[1], 3);
      expect(again.progress.hints, AppConstants.startingHints - 1);
    });

    test('corrupted save data falls back to safe defaults', () async {
      final app = await makeApp(prefs: {
        StorageService.progressKey: '{not json',
        StorageService.settingsKey: '[1,2,3]',
      });
      expect(app.progress.highestUnlocked, 1);
      expect(app.settings.sound, isTrue);

      final repaired = ProgressData.fromJson(jsonDecode(
          '{"unlocked": -5, "stars": {"1": 9, "x": 2, "3": "a", "2": 2}, "hints": 5000, "dailyLast": "nope"}'));
      expect(repaired.stars, {1: 3, 2: 2});
      expect(repaired.highestUnlocked, 3, reason: 'completed levels imply unlocks');
      expect(repaired.hints, AppConstants.maxHints);
      expect(repaired.lastDailyKey, isNull);
    });

    test('reset progress clears everything but keeps settings', () async {
      final app = await makeApp();
      await app.updateSettings((s) => s.music = false);
      await app.completeLevel(levelId: 1, arrows: 5, livesLeft: 3, moves: 5, hintsUsed: 0, undosUsed: 0);
      await app.resetProgress();
      expect(app.progress.completedCount, 0);
      expect(app.progress.highestUnlocked, 1);
      expect(app.settings.music, isFalse);
    });

    test('settings persist', () async {
      final app = await makeApp();
      await app.updateSettings((s) {
        s.sound = false;
        s.haptics = false;
        s.themeMode = ThemeMode.dark;
      });
      expect(app.audio.soundEnabled, isFalse);
      expect(app.haptics.enabled, isFalse);
      final again = AppController(storage: app.storage, levels: app.levels);
      expect(again.settings.sound, isFalse);
      expect(again.settings.themeMode, ThemeMode.dark);
    });

    test('scores and stars', () {
      expect(AppController.starsFor(3), 3);
      expect(AppController.starsFor(1), 1);
      expect(AppController.scoreFor(arrows: 10, livesLeft: 3, hintsUsed: 0, undosUsed: 0), 1750);
      expect(AppController.scoreFor(arrows: 2, livesLeft: 1, hintsUsed: 9, undosUsed: 9), 40);
    });
  });

  group('Daily puzzle rewards & streaks', () {
    test('reward once per date and streak grows on consecutive days', () async {
      var now = DateTime(2026, 12, 10, 9);
      final app = await makeApp(clock: () => now);
      final r1 = await app.completeDaily(
          dateKey: '2026-12-10', arrows: 10, livesLeft: 3, hintsUsed: 0, undosUsed: 0);
      expect(r1.hintsEarned, AppConstants.dailyHintReward);
      expect(app.currentDailyStreak, 1);
      expect(app.dailyDoneToday, isTrue);

      final again = await app.completeDaily(
          dateKey: '2026-12-10', arrows: 10, livesLeft: 3, hintsUsed: 0, undosUsed: 0);
      expect(again.hintsEarned, 0);
      expect(app.progress.dailyCompletedTotal, 1);

      now = DateTime(2026, 12, 11, 20);
      expect(app.dailyDoneToday, isFalse);
      expect(app.currentDailyStreak, 1, reason: 'still alive the next day');
      await app.completeDaily(dateKey: '2026-12-11', arrows: 10, livesLeft: 3, hintsUsed: 0, undosUsed: 0);
      expect(app.currentDailyStreak, 2);

      now = DateTime(2026, 12, 14);
      expect(app.currentDailyStreak, 0, reason: 'missed days break the streak');
      await app.completeDaily(dateKey: '2026-12-14', arrows: 10, livesLeft: 3, hintsUsed: 0, undosUsed: 0);
      expect(app.currentDailyStreak, 1);
      expect(app.progress.bestDailyStreak, 2);
    });
  });

  group('GameController', () {
    test('hint spends inventory, highlights without removing; none left is reported', () async {
      final app = await makeApp();
      app.progress.hints = 1;
      final c = GameController(level: readLevel(10), app: app);
      expect(await c.useHint(), HintOutcome.shown);
      expect(c.hintedArrow, isNotNull);
      expect(c.engine.isActive(c.hintedArrow!), isTrue);
      expect(app.progress.hints, 0);
      // Tapping the hinted arrow escapes it and clears the hint.
      c.tapArrow(c.hintedArrow!);
      await c.animationDone();
      expect(c.hintedArrow, isNull);
      expect(await c.useHint(), HintOutcome.noneLeft);
      c.dispose();
    });

    test('completing a level through the controller records progress', () async {
      final app = await makeApp();
      final level = readLevel(1);
      final c = GameController(level: level, app: app);
      for (final id in level.solution) {
        c.tapArrow(id);
        await c.animationDone();
      }
      expect(c.phase, GamePhase.completed);
      expect(c.reward, isNotNull);
      expect(app.progress.isCompleted(1), isTrue);
      expect(app.progress.highestUnlocked, 2);
      c.dispose();
    });

    test('session is saved after moves and resumes', () async {
      final app = await makeApp();
      final level = readLevel(3);
      final c = GameController(level: level, app: app);
      c.tapArrow(level.solution.first);
      await c.animationDone();
      expect(app.progress.session?.levelId, 3);
      final resumed = GameController(level: level, app: app, resumeFrom: app.progress.session);
      expect(resumed.engine.removedArrows, 1);
      c.dispose();
      resumed.dispose();
    });
  });
}
