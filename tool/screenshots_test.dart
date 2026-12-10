// Renders preview screenshots of the main screens with real fonts.
//
// Usage: flutter test tool/screenshots_test.dart --update-goldens
// Output: tool/screens/*.png (preview only; not part of the test suite).
import 'dart:io';

import 'package:arrowpuzzle/app/app.dart';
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

void main() {
  setUpAll(loadFonts);

  Future<void> shot(WidgetTester tester, String name) async {
    await expectLater(find.byType(ArrowEscapeApp), matchesGoldenFile('screens/$name.png'));
  }

  testWidgets('screens', (tester) async {
    usePhone(tester, width: 390, height: 844);
    final app = await makeApp(clock: () => DateTime(2026, 12, 10));
    for (var id = 1; id <= 140; id++) {
      app.progress.stars[id] = id % 7 == 0 ? 2 : 3;
    }
    app.progress.highestUnlocked = 141;
    await pumpApp(tester, app);
    await shot(tester, '1_home');

    await tester.tap(find.byKey(const ValueKey('home-play')));
    await tester.pumpAndSettle();
    final level = readLevel(141);
    await tapArrow(tester, level, level.solution[0]);
    await tapArrow(tester, level, level.solution[1]);
    await tester.tap(find.byKey(const ValueKey('tool-hint')));
    await pumpFrames(tester, const Duration(milliseconds: 300));
    await shot(tester, '2_game');

    await tester.tap(find.byKey(const ValueKey('game-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-levels')));
    await tester.pumpAndSettle();
    await shot(tester, '3_levels');
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await app.updateSettings((s) => s.themeMode = ThemeMode.dark);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-continue')));
    await tester.pumpAndSettle();
    await shot(tester, '4_game_dark');
  });
}
