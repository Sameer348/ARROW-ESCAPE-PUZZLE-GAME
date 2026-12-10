// Renders Play Store screenshots (1080x1920) and the feature graphic (1024x500).
//
// Usage: FLUTTER_ROOT=<flutter sdk> flutter test tool/store_assets_test.dart --update-goldens
// Output: store/screenshots/*.png and store/feature_graphic.png
import 'dart:io';

import 'package:arrowpuzzle/app/app.dart';
import 'package:arrowpuzzle/app/routes.dart';
import 'package:arrowpuzzle/features/gameplay/game_screen.dart';
import 'package:arrowpuzzle/core/widgets/logo.dart';
import 'package:arrowpuzzle/game/rendering/arrow_painter.dart';
import 'package:arrowpuzzle/core/theme/app_theme.dart';
import 'package:arrowpuzzle/models/arrow_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/test_app.dart';

Future<void> loadFonts() async {
  final root = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$root/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

Future<void> shot(String name) =>
    expectLater(find.byType(ArrowEscapeApp), matchesGoldenFile('../store/screenshots/$name.png'));

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  testWidgets('play store screenshots', (tester) async {
    usePhone(tester, width: 360, height: 640);
    final app = await makeApp(clock: () => DateTime(2026, 12, 10));
    for (var id = 1; id <= 340; id++) {
      app.progress.stars[id] = id % 9 == 0 ? 2 : 3;
    }
    app.progress.highestUnlocked = 341;
    app.progress.dailyStreak = 6;
    app.progress.bestDailyStreak = 12;
    app.progress.dailyCompletedTotal = 31;
    app.progress.lastDailyKey = '2026-12-09';
    await pumpApp(tester, app);
    await shot('1_home');

    // Gameplay with a hint highlighted.
    await tester.tap(find.byKey(const ValueKey('home-play')));
    await tester.pumpAndSettle();
    final level = readLevel(341);
    for (var i = 0; i < 3; i++) {
      await tapArrow(tester, level, level.solution[i]);
    }
    await tester.tap(find.byKey(const ValueKey('tool-hint')));
    await pumpFrames(tester, const Duration(milliseconds: 350));
    await shot('2_gameplay');
    await back(tester);

    // Level select.
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    await shot('3_levels');
    await back(tester);

    // Daily puzzle.
    await tester.tap(find.byKey(const ValueKey('home-daily')));
    await tester.pumpAndSettle();
    await shot('4_daily');
    await back(tester);

    // Victory screen.
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-tile-312')));
    await tester.pumpAndSettle();
    await solveOnBoard(tester, readLevel(312));
    await shot('5_level_complete');
    await tester.tap(find.byKey(const ValueKey('completion-home')));
    await tester.pumpAndSettle();

    // Dark theme, a dense late-game board.
    await app.updateSettings((s) => s.themeMode = ThemeMode.dark);
    app.progress.highestUnlocked = 1000;
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(Routes.game,
        arguments: const GameArgs.campaign(801));
    await tester.pumpAndSettle();
    final hard = readLevel(801);
    for (var i = 0; i < 4; i++) {
      await tapArrow(tester, hard, hard.solution[i]);
    }
    await tester.pumpAndSettle();
    await shot('6_dark_mode');
    await back(tester);

    await tester.tap(find.byKey(const ValueKey('home-settings')));
    await tester.pumpAndSettle();
    await shot('7_settings');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 500);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const RepaintBoundary(
        key: ValueKey('feature'),
        // Designed at 512x250 and scaled 2x to the required 1024x500.
        child: Material(child: FittedBox(child: SizedBox(width: 512, height: 250, child: _FeatureGraphic()))),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(const ValueKey('feature')), matchesGoldenFile('../store/feature_graphic.png'));
  });
}

class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6C5CFF), Color(0xFF3F2FD9), Color(0xFF2A1F8F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(children: [
        const Positioned.fill(child: CustomPaint(painter: _ArrowField())),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(children: [
            const GameLogo(size: 130),
            const SizedBox(width: 28),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Arrow Escape',
                      style: TextStyle(
                          fontFamily: 'Roboto',
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          height: 1)),
                  const SizedBox(height: 4),
                  const Text('P U Z Z L E',
                      style: TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFFFFC53D),
                          fontSize: 16,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('1000 levels · Offline · No ads',
                        style: TextStyle(
                            fontFamily: 'Roboto',
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// Faint decorative arrows on the right side of the feature graphic.
class _ArrowField extends CustomPainter {
  const _ArrowField();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 34.0;
    canvas.save();
    canvas.translate(size.width - cell * 6.2, cell * 0.3);
    const arrows = [
      ArrowModel(id: 0, head: GridPos(1, 0), direction: ArrowDirection.up, length: 3),
      ArrowModel(id: 1, head: GridPos(5, 1), direction: ArrowDirection.right, length: 3),
      ArrowModel(id: 2, head: GridPos(2, 5), direction: ArrowDirection.down, length: 3),
      ArrowModel(id: 3, head: GridPos(3, 3), direction: ArrowDirection.left, length: 1),
      ArrowModel(id: 4, head: GridPos(5, 6), direction: ArrowDirection.right, length: 2),
      ArrowModel(id: 5, head: GridPos(0, 6), direction: ArrowDirection.down, length: 3),
    ];
    const colors = GameColors.dark;
    for (final a in arrows) {
      ArrowShape.paint(canvas, a, cell, color: colors.arrowColor(a.direction), opacity: 0.22);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArrowField old) => false;
}
