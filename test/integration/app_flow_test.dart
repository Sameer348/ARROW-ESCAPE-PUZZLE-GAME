// End-to-end flows through the real app widget tree (headless).
//
// These drive the full app — screens, board gestures, animations, engine,
// storage — exactly as a player would, but run under `flutter test` without
// a device.
import 'dart:io';

import 'package:arrowpuzzle/app/app_controller.dart';
import 'package:arrowpuzzle/game/engine/puzzle_solver.dart';
import 'package:arrowpuzzle/models/level_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Fails the test if anything tries to open a network connection.
class _NoNetwork extends HttpOverrides {
  int attempts = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw StateError('Network access attempted');
  }
}

Future<void> openLevelFromHome(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('home-play')));
  await tester.pumpAndSettle();
}

int blockedArrowOf(LevelModel level) {
  final free = PuzzleSolver.freeArrows(level.width, level.height, level.arrows).toSet();
  return level.arrows.firstWhere((a) => !free.contains(a.id)).id;
}

void main() {
  testWidgets('complete level 1, see victory screen, go to next level', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    await pumpApp(tester, app);
    await openLevelFromHome(tester);

    final level = readLevel(1);
    await solveOnBoard(tester, level);

    expect(find.byKey(const ValueKey('completion-title')), findsOneWidget);
    expect(find.text('Level Complete!'), findsOneWidget);
    expect(app.progress.isCompleted(1), isTrue);
    expect(app.progress.stars[1], 3);
    expect(app.progress.highestUnlocked, 2);

    await tester.tap(find.byKey(const ValueKey('completion-next')));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsOneWidget);
  });

  testWidgets('blocked taps cost lives, game over, retry restores lives', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    app.progress.highestUnlocked = 20;
    await pumpApp(tester, app);
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-tile-20')));
    await tester.pumpAndSettle();

    final level = readLevel(20);
    final blocked = blockedArrowOf(level);
    await tapArrow(tester, level, blocked);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
    await tapArrow(tester, level, blocked);
    await tapArrow(tester, level, blocked);
    await tester.pumpAndSettle();
    expect(find.text('Out of Lives'), findsOneWidget);
    expect(app.progress.isCompleted(20), isFalse);

    await tester.tap(find.byKey(const ValueKey('gameover-retry')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
    expect(find.text('0 / ${level.arrows.length}'), findsOneWidget);
  });

  testWidgets('restart and undo', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    app.progress.highestUnlocked = 30;
    await pumpApp(tester, app);
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-tile-30')));
    await tester.pumpAndSettle();
    final level = readLevel(30);
    final n = level.arrows.length;

    await tapArrow(tester, level, level.solution[0]);
    await tapArrow(tester, level, level.solution[1]);
    expect(find.text('2 / $n'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tool-undo')));
    await tester.pumpAndSettle();
    expect(find.text('1 / $n'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tool-undo')));
    await tester.pumpAndSettle();
    expect(find.text('0 / $n'), findsOneWidget);

    await tapArrow(tester, level, level.solution[0]);
    await tapArrow(tester, level, blockedArrowOf(level));
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('tool-restart')));
    await tester.pumpAndSettle();
    expect(find.text('0 / $n'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
  });

  testWidgets('hint highlights a valid arrow and uses one hint', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    await pumpApp(tester, app);
    await openLevelFromHome(tester);
    final before = app.progress.hints;
    await tester.tap(find.byKey(const ValueKey('tool-hint')));
    await pumpFrames(tester, const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(app.progress.hints, before - 1);
    expect(find.text('${before - 1}'), findsOneWidget);
    // Hint never removes an arrow by itself.
    expect(find.text('0 / ${readLevel(1).arrows.length}'), findsOneWidget);
  });

  testWidgets('navigate worlds in level select', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    await pumpApp(tester, app);
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    for (final w in [2, 5, 10]) {
      await tester.dragUntilVisible(
          find.byKey(ValueKey('world-tab-$w')), find.byKey(const ValueKey('world-tabs')), const Offset(-120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('world-tab-$w')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('world-progress-$w')), findsOneWidget);
    }
    expect(find.text('World 10 · Ultimate'), findsOneWidget);
  });

  testWidgets('progress survives an app restart; Continue resumes a level', (tester) async {
    usePhone(tester);
    final app = await makeApp();
    await pumpApp(tester, app);
    await openLevelFromHome(tester);
    await solveOnBoard(tester, readLevel(1));
    await tester.tap(find.byKey(const ValueKey('completion-next')));
    await tester.pumpAndSettle();
    final level2 = readLevel(2);
    await tapArrow(tester, level2, level2.solution.first);
    await tester.tap(find.byKey(const ValueKey('game-back')));
    await tester.pumpAndSettle();

    // "Restart" the app with the same storage.
    final restarted = AppController(storage: app.storage, levels: app.levels);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, restarted);
    expect(restarted.progress.isCompleted(1), isTrue);
    expect(find.text('Resume level 2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('1 / ${level2.arrows.length}'), findsOneWidget);
  });

  testWidgets('daily puzzle plays offline and rewards once', (tester) async {
    usePhone(tester);
    final net = _NoNetwork();
    HttpOverrides.global = net;
    addTearDown(() => HttpOverrides.global = null);

    final now = DateTime(2026, 12, 10, 12);
    final app = await makeApp(clock: () => now);
    await pumpApp(tester, app);
    await tester.tap(find.byKey(const ValueKey('home-daily')));
    await tester.pumpAndSettle();
    expect(find.text('10 December 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily-play')));
    await tester.pumpAndSettle();
    expect(find.text('Daily Puzzle'), findsWidgets);

    final daily = app.levels.dailyFor(now);
    await solveOnBoard(tester, daily);
    expect(find.text('Daily Complete!'), findsOneWidget);
    expect(app.dailyDoneToday, isTrue);
    expect(app.currentDailyStreak, 1);
    await tester.tap(find.byKey(const ValueKey('completion-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);
    expect(net.attempts, 0, reason: 'the game must never touch the network');
  });
}
