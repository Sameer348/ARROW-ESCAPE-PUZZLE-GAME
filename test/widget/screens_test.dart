import 'package:arrowpuzzle/app/app_controller.dart';
import 'package:arrowpuzzle/core/constants/app_constants.dart';
import 'package:arrowpuzzle/core/constants/legal_text.dart';
import 'package:arrowpuzzle/features/completion/completion_dialog.dart';
import 'package:arrowpuzzle/features/gameplay/game_dialogs.dart';
import 'package:arrowpuzzle/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Widget wrapDialog(AppController app, Widget child) => AppScope(
      controller: app,
      child: MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)),
    );

void main() {
  group('Home screen', () {
    testWidgets('shows title, stats and all buttons', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await pumpApp(tester, app);
      expect(find.text('Arrow Escape'), findsOneWidget);
      for (final key in ['home-play', 'home-continue', 'home-levels', 'home-daily', 'home-settings']) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('stat-Levels')), findsOneWidget);
      expect(find.text('World 1 · Beginner'), findsOneWidget);
    });

    testWidgets('fits a small phone without overflow', (tester) async {
      usePhone(tester, width: 320, height: 568);
      final app = await makeApp();
      await pumpApp(tester, app);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark theme renders', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await app.updateSettings((s) => s.themeMode = ThemeMode.dark);
      await pumpApp(tester, app);
      final context = tester.element(find.text('Arrow Escape'));
      expect(Theme.of(context).brightness, Brightness.dark);
    });
  });

  group('Gameplay screen', () {
    testWidgets('shows top bar, board and toolbar', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-play')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('game-title')), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('puzzle-board')), findsOneWidget);
      expect(find.byKey(const ValueKey('lives')), findsOneWidget);
      for (final key in ['tool-undo', 'tool-hint', 'tool-restart', 'tool-pause']) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      final level = readLevel(1);
      expect(find.text('0 / ${level.arrows.length}'), findsOneWidget);
    });

    testWidgets('big boards fit on a small phone', (tester) async {
      usePhone(tester, width: 320, height: 568);
      final app = await makeApp();
      for (var id = 1; id < 1000; id++) {
        app.progress.stars[id] = 3;
      }
      app.progress.highestUnlocked = 1000;
      await pumpApp(tester, app);
      expect(find.text('Level 1000'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-play')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Level 1000'), findsOneWidget);
      final rect = tester.getRect(find.byKey(const ValueKey('puzzle-board')));
      expect(rect.right, lessThanOrEqualTo(320));
      expect(rect.width / readLevel(1000).width, greaterThanOrEqualTo(26), reason: 'cells stay tappable on a 320x568 screen');
    });

    testWidgets('pause dialog resumes', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-play')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tool-pause')));
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pause-resume')));
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsNothing);
    });
  });

  group('Level selection', () {
    testWidgets('shows worlds, locked and unlocked levels', (tester) async {
      usePhone(tester);
      final semantics = tester.ensureSemantics();
      final app = await makeApp();
      await app.completeLevel(levelId: 1, arrows: 3, livesLeft: 3, moves: 3, hintsUsed: 0, undosUsed: 0);
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-levels')));
      await tester.pumpAndSettle();
      expect(find.text('Levels'), findsOneWidget);
      expect(find.byKey(const ValueKey('world-tab-1')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Level 1, 3 stars')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Level 2, 0 stars')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Level 3 locked')), findsOneWidget);
      expect(find.text('1 of 100 completed'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('world-tab-3')));
      await tester.pumpAndSettle();
      expect(find.text('World 3 · Normal'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Level 201 locked')), findsOneWidget);
      semantics.dispose();
    });
  });

  group('Settings', () {
    testWidgets('toggles persist and privacy/version are shown', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('setting-sound')));
      await tester.pumpAndSettle();
      expect(app.settings.sound, isFalse);
      await tester.tap(find.byKey(const ValueKey('setting-haptics')));
      await tester.pumpAndSettle();
      expect(app.settings.haptics, isFalse);
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(app.settings.themeMode, ThemeMode.dark);
      expect(find.text('${AppConstants.appVersion} (${AppConstants.buildNumber})'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('setting-privacy')));
      await tester.pumpAndSettle();
      expect(find.text(AppConstants.privacyStatement), findsOneWidget);
    });

    testWidgets('full privacy policy and terms of service are in the app', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-settings')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.byKey(const ValueKey('setting-privacy')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('setting-privacy')));
      await tester.pumpAndSettle();
      final contact = find.textContaining(LegalText.contactEmail);
      await tester.scrollUntilVisible(contact, 300, scrollable: find.byType(Scrollable).first);
      expect(contact, findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.byKey(const ValueKey('setting-terms')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('setting-terms')));
      await tester.pumpAndSettle();
      expect(find.text('Terms of Service'), findsOneWidget);
      expect(find.text('1. Acceptance of terms'), findsOneWidget);
      final termsContact = find.textContaining(LegalText.contactEmail);
      await tester.scrollUntilVisible(termsContact, 300, scrollable: find.byType(Scrollable).first);
      expect(termsContact, findsOneWidget);
    });

    testWidgets('reset progress asks for confirmation', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await app.completeLevel(levelId: 1, arrows: 3, livesLeft: 3, moves: 3, hintsUsed: 0, undosUsed: 0);
      await pumpApp(tester, app);
      await tester.tap(find.byKey(const ValueKey('home-settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('setting-reset')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reset-cancel')));
      await tester.pumpAndSettle();
      expect(app.progress.completedCount, 1);
      await tester.tap(find.byKey(const ValueKey('setting-reset')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reset-confirm')));
      await tester.pumpAndSettle();
      expect(app.progress.completedCount, 0);
    });
  });

  group('Dialogs', () {
    testWidgets('completion dialog shows stars, stats and buttons', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await tester.pumpWidget(wrapDialog(
        app,
        const CompletionDialog(
          title: 'Level Complete!',
          levelLabel: 'World 1',
          reward: CompletionReward(
              stars: 2, score: 900, bestScore: 900, isNewBest: true, hintsEarned: 1, firstCompletion: true),
          moves: 7,
          par: 5,
          hasNext: true,
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Level Complete!'), findsOneWidget);
      expect(find.text('7  (par 5)'), findsOneWidget);
      expect(find.text('900'), findsWidgets);
      expect(find.text('+1 hint earned'), findsOneWidget);
      expect(find.byKey(const ValueKey('completion-next')), findsOneWidget);
      expect(find.byKey(const ValueKey('completion-replay')), findsOneWidget);
      expect(find.byKey(const ValueKey('completion-home')), findsOneWidget);
    });

    testWidgets('game-over dialog shows retry and home', (tester) async {
      usePhone(tester);
      final app = await makeApp();
      await tester.pumpWidget(wrapDialog(app, const GameOverDialog(levelTitle: 'Level 4', arrowsLeft: 3)));
      await tester.pumpAndSettle();
      expect(find.text('Out of Lives'), findsOneWidget);
      expect(find.byKey(const ValueKey('gameover-retry')), findsOneWidget);
      expect(find.byKey(const ValueKey('gameover-home')), findsOneWidget);
    });
  });
}
