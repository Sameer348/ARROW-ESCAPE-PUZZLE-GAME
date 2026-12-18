// Renders App Store marketing screenshots and the promo feature image.
//
// Usage: FLUTTER_ROOT=<flutter sdk> flutter test tool/store_assets_test.dart --update-goldens
// Output:
//   store/app_store/iphone_6.9/*.png   1320 x 2868 (iPhone 6.9")
//   store/app_store/ipad_13/*.png      2064 x 2752 (iPad 13")
//   store/feature_image.png            1920 x 1080 promo banner
//   store/google_play/screenshots/*    Play phone 1080 x 1920, 7" tablet 1200 x 1920, 10" tablet 1600 x 2560
//   store/google_play/feature_graphic_1024x500.png
import 'dart:io';
import 'dart:math' as math;

import 'package:arrowpuzzle/app/app.dart';
import 'package:arrowpuzzle/app/app_controller.dart';
import 'package:arrowpuzzle/app/routes.dart';
import 'package:arrowpuzzle/core/widgets/logo.dart';
import 'package:arrowpuzzle/features/gameplay/game_screen.dart';
import 'package:arrowpuzzle/game/rendering/arrow_painter.dart';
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

// ------------------------------------------------------------------ devices

class Device {
  const Device(
    this.folder,
    this.canvas,
    this.ratio,
    this.screen,
    this.safeTop,
    this.safeBottom, {
    required this.tablet,
    this.android = false,
    this.out = 'app_store',
  });
  final String folder;
  final Size canvas; // logical canvas
  final double ratio; // pixel ratio of the output image
  final Size screen; // logical app screen inside the frame
  final double safeTop;
  final double safeBottom;
  final bool tablet;
  final bool android;
  final String out; // folder under store/
}

const iphone = Device('iphone_6.9', Size(440, 956), 3, Size(402, 874), 54, 34, tablet: false);
const ipad = Device('ipad_13', Size(1032, 1376), 2, Size(834, 1194), 24, 20, tablet: true);
const playPhone = Device(
  'phone',
  Size(360, 640),
  3,
  Size(393, 852),
  36,
  24,
  tablet: false,
  android: true,
  out: 'google_play/screenshots',
);
const playTablet7 = Device(
  'tablet_7in',
  Size(600, 960),
  2,
  Size(600, 960),
  28,
  20,
  tablet: true,
  android: true,
  out: 'google_play/screenshots',
);
const playTablet10 = Device(
  'tablet_10in',
  Size(800, 1280),
  2,
  Size(800, 1280),
  28,
  20,
  tablet: true,
  android: true,
  out: 'google_play/screenshots',
);

const sunset = [Color(0xFFFFB347), Color(0xFFFF6A5C), Color(0xFFE23E7A)];
const violet = [Color(0xFF7B6CFF), Color(0xFF5038E0), Color(0xFF2E1F9A)];
const lagoon = [Color(0xFF2DD4BF), Color(0xFF0EA5A0), Color(0xFF0B6E87)];
const night = [Color(0xFF2B2E6B), Color(0xFF1B1C43), Color(0xFF100F2A)];

// ------------------------------------------------------------------ frame

/// A marketing frame: gradient, headline, and the live app in a device.
class MarketingFrame extends StatelessWidget {
  const MarketingFrame({
    super.key,
    required this.device,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.app,
    this.darkStatusBar = true,
  });

  final Device device;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final AppController app;
  final bool darkStatusBar;

  @override
  Widget build(BuildContext context) {
    final d = device;
    final titleSize = d.tablet ? 58.0 : 36.0;
    final bezel = d.tablet ? 18.0 : 12.0;
    final radius = d.android ? (d.tablet ? 28.0 : 34.0) : (d.tablet ? 42.0 : 54.0);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: d.canvas.width,
        height: d.canvas.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Sparkles())),
            Column(
              children: [
                SizedBox(height: d.tablet ? 70 : 64),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: d.tablet ? 80 : 28),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: titleSize,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: const [Shadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4))],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: d.tablet ? 26 : 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                SizedBox(height: d.tablet ? 44 : 30),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                      child: Container(
                        padding: EdgeInsets.all(bezel),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111218),
                          borderRadius: BorderRadius.circular(radius + bezel),
                          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 40, offset: Offset(0, 20))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(radius),
                          child: SizedBox.fromSize(
                            size: d.screen,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: MediaQuery(
                                    data: MediaQueryData(
                                      size: d.screen,
                                      devicePixelRatio: d.ratio,
                                      padding: EdgeInsets.only(top: d.safeTop, bottom: d.safeBottom),
                                      viewPadding: EdgeInsets.only(top: d.safeTop, bottom: d.safeBottom),
                                    ),
                                    child: ArrowEscapeApp(controller: app),
                                  ),
                                ),
                                _StatusBar(device: d, dark: darkStatusBar),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.device, required this.dark});
  final Device device;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = dark ? const Color(0xFF1E1B3A) : Colors.white;
    final style = TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, fontSize: 16, color: c);
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: device.safeTop,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: device.tablet ? 28 : 38),
        child: Row(
          children: [
            Text(device.android ? '12:30' : '9:41', style: style),
            const Spacer(),
            if (device.android && !device.tablet)
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
              )
            else if (!device.tablet)
              Container(
                width: 120,
                height: 34,
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
              ),
            const Spacer(),
            Icon(Icons.signal_cellular_alt_rounded, size: 18, color: c),
            const SizedBox(width: 4),
            Icon(Icons.wifi_rounded, size: 18, color: c),
            const SizedBox(width: 4),
            Icon(Icons.battery_full_rounded, size: 20, color: c),
          ],
        ),
      ),
    );
  }
}

/// Faint arrow confetti behind the headline.
class _Sparkles extends CustomPainter {
  const _Sparkles();

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(11);
    final cell = size.width / 14;
    for (var i = 0; i < 9; i++) {
      final dir = ArrowDirection.values[r.nextInt(4)];
      final a = ArrowModel(id: i, head: const GridPos(0, 0), direction: dir, length: 1 + r.nextInt(2));
      canvas.save();
      canvas.translate(r.nextDouble() * size.width - cell / 2, r.nextDouble() * size.height * 0.3);
      ArrowShape.paint(canvas, a, cell, color: Colors.white, opacity: 0.12);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Sparkles old) => false;
}

// ------------------------------------------------------------------ scenes

Future<AppController> seededApp({ThemeMode theme = ThemeMode.light}) async {
  final app = await makeApp(clock: () => DateTime(2026, 12, 10));
  for (var id = 1; id <= 340; id++) {
    app.progress.stars[id] = id % 9 == 0 ? 2 : 3;
  }
  app.progress.highestUnlocked = 341;
  app.progress.hints = 7;
  app.progress.dailyStreak = 6;
  app.progress.bestDailyStreak = 12;
  app.progress.dailyCompletedTotal = 31;
  app.progress.lastDailyKey = '2026-12-09';
  app.settings.themeMode = theme;
  return app;
}

// Golden files are captured at 1 image pixel per logical pixel, so the view
// is sized in output pixels and the design is scaled up to fill it.
void useCanvas(WidgetTester tester, Size pixels) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = pixels;
  addTearDown(tester.view.reset);
}

Widget scaled(Size pixels, Widget child) => SizedBox.fromSize(
  size: pixels,
  child: FittedBox(fit: BoxFit.fill, child: child),
);

Future<void> openLevel(WidgetTester tester, int id) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(Routes.game, arguments: GameArgs.campaign(id));
  await tester.pumpAndSettle();
}

Future<void> openRoute(WidgetTester tester, String route) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(route);
  await tester.pumpAndSettle();
}

typedef Scene = Future<void> Function(WidgetTester tester, AppController app);

class Shot {
  const Shot(this.file, this.title, this.subtitle, this.colors, this.scene, {this.theme = ThemeMode.light});
  final String file;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final Scene scene;
  final ThemeMode theme;
}

final shots = <Shot>[
  Shot('1_tap_slide_escape', 'Tap. Slide.\nEscape!', 'Clear every arrow from the board', sunset, (tester, app) async {
    await openLevel(tester, 341);
    final level = readLevel(341);
    for (var i = 0; i < 4; i++) {
      await tapArrow(tester, level, level.solution[i]);
    }
    // Catch the next arrow mid-flight.
    final r = tester.getRect(find.byKey(const ValueKey('puzzle-board')));
    final cell = r.width / level.width;
    final head = level.arrows[level.solution[4]].head;
    await tester.tapAt(r.topLeft + Offset((head.x + 0.5) * cell, (head.y + 0.5) * cell));
    await pumpFrames(tester, const Duration(milliseconds: 112));
  }),
  Shot('2_1000_levels', '1000 Levels', '10 worlds from Beginner to Ultimate', violet, (tester, app) async {
    await openRoute(tester, Routes.levels);
  }),
  Shot('3_smart_hints', 'Stuck? Get a\nSmart Hint', 'Hints show a safe move. You decide.', lagoon, (tester, app) async {
    await openLevel(tester, 512);
    final level = readLevel(512);
    for (var i = 0; i < 3; i++) {
      await tapArrow(tester, level, level.solution[i]);
    }
    await tester.tap(find.byKey(const ValueKey('tool-hint')));
    await pumpFrames(tester, const Duration(milliseconds: 350));
  }),
  Shot('4_daily_puzzle', 'A New Puzzle\nEvery Day', 'Keep your streak alive', sunset, (tester, app) async {
    await openRoute(tester, Routes.daily);
  }),
  Shot('5_three_stars', 'Earn All\n3 Stars', 'Plan ahead. Every life counts.', violet, (tester, app) async {
    await openLevel(tester, 312);
    await solveOnBoard(tester, readLevel(312));
    await pumpFrames(tester, const Duration(milliseconds: 1400));
  }),
  Shot('6_dark_mode', 'Gorgeous\nDark Mode', 'Easy on the eyes, day or night', night, (tester, app) async {
    await openLevel(tester, 801);
    final level = readLevel(801);
    for (var i = 0; i < 4; i++) {
      await tapArrow(tester, level, level.solution[i]);
    }
  }, theme: ThemeMode.dark),
  Shot(
    '7_offline_no_ads',
    '100% Offline\nNo Ads',
    'No account. No tracking. Just puzzles.',
    lagoon,
    (tester, app) async {},
  ),
];

void main() {
  setUpAll(loadFonts);

  for (final device in [iphone, ipad, playPhone, playTablet7, playTablet10]) {
    for (final s in shots) {
      testWidgets('${device.folder} ${s.file}', (tester) async {
        final px = device.canvas * device.ratio;
        useCanvas(tester, px);
        final app = await seededApp(theme: s.theme);
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('frame'),
            child: scaled(
              px,
              MarketingFrame(
                device: device,
                title: s.title,
                subtitle: s.subtitle,
                colors: s.colors,
                app: app,
                darkStatusBar: s.theme != ThemeMode.dark,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await s.scene(tester, app);
        await expectLater(
          find.byKey(const ValueKey('frame')),
          matchesGoldenFile('../store/${device.out}/${device.folder}/${s.file}.png'),
        );
      });
    }
  }

  testWidgets('feature image', (tester) async {
    const px = Size(1920, 1080);
    useCanvas(tester, px);
    final app = await seededApp();
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('feature'),
        child: scaled(px, FeatureImage(app: app)),
      ),
    );
    await tester.pumpAndSettle();
    await openLevel(tester, 341);
    await expectLater(find.byKey(const ValueKey('feature')), matchesGoldenFile('../store/feature_image.png'));
  });

  testWidgets('play feature graphic', (tester) async {
    const px = Size(1024, 500);
    useCanvas(tester, px);
    final app = await seededApp();
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('feature'),
        child: scaled(
          px,
          FeatureImage(
            app: app,
            width: 1024,
            height: 500,
            phoneScale: 0.5,
            phoneTop: 26,
            logo: 92,
            title: 68,
            tagline: 26,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openLevel(tester, 341);
    await expectLater(
      find.byKey(const ValueKey('feature')),
      matchesGoldenFile('../store/google_play/feature_graphic_1024x500.png'),
    );
  });
}

// ------------------------------------------------------------------ feature image

/// 1920x1080 promo banner: logo and headline on the left, a tilted phone
/// with live gameplay on the right, arrows bursting out of the screen.
class FeatureImage extends StatelessWidget {
  const FeatureImage({
    super.key,
    required this.app,
    this.width = 960,
    this.height = 540,
    this.phoneScale = 0.55,
    this.phoneTop = 34,
    this.logo = 116,
    this.title = 72,
    this.tagline = 28,
  });
  final AppController app;
  final double width, height, phoneScale, phoneTop, logo, title, tagline;

  @override
  Widget build(BuildContext context) {
    const screen = Size(390, 844);
    Widget badge(IconData icon, String text) => Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.6, -0.5),
            radius: 1.4,
            colors: [Color(0xFFFFC75A), Color(0xFFFF7A50), Color(0xFFE23E7A), Color(0xFF6B2C9E)],
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Rays())),
            // Arrows bursting out of the phone.
            const Positioned.fill(child: CustomPaint(painter: _BurstArrows())),
            Positioned(
              right: 78,
              top: phoneTop,
              child: Transform.rotate(
                angle: 0.12,
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111218),
                    borderRadius: BorderRadius.circular(46),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 40, offset: Offset(10, 24))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(38),
                    child: SizedBox(
                      width: screen.width * phoneScale,
                      height: screen.height * phoneScale,
                      child: FittedBox(
                        child: SizedBox.fromSize(
                          size: screen,
                          child: MediaQuery(
                            data: const MediaQueryData(
                              size: screen,
                              devicePixelRatio: 3,
                              padding: EdgeInsets.only(top: 44, bottom: 30),
                            ),
                            child: ArrowEscapeApp(controller: app),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 64,
              top: 0,
              bottom: 0,
              width: 520,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GameLogo(size: logo),
                  SizedBox(height: logo * 0.22),
                  Text(
                    'Arrow Escape',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontSize: title,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      shadows: const [Shadow(color: Color(0x55000000), blurRadius: 16, offset: Offset(0, 6))],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Can you set every arrow free?',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: tagline,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: tagline),
                  Wrap(
                    runSpacing: 12,
                    children: [
                      badge(Icons.grid_view_rounded, '1000 Levels'),
                      badge(Icons.today_rounded, 'Daily Puzzle'),
                      badge(Icons.wifi_off_rounded, 'Offline · No Ads'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rays extends CustomPainter {
  const _Rays();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.78, size.height * 0.5);
    final p = Paint()..color = Colors.white.withValues(alpha: 0.07);
    for (var i = 0; i < 24; i += 2) {
      final a0 = i * math.pi / 12, a1 = a0 + math.pi / 12;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + math.cos(a0) * 1400, c.dy + math.sin(a0) * 1400)
          ..lineTo(c.dx + math.cos(a1) * 1400, c.dy + math.sin(a1) * 1400)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Rays old) => false;
}

/// Chunky arrows flying out from behind the phone, with speed trails.
class _BurstArrows extends CustomPainter {
  const _BurstArrows();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 46.0;
    final items = <(Offset, ArrowDirection, int, Color)>[
      (const Offset(600, 38), ArrowDirection.up, 2, const Color(0xFFFFFFFF)),
      (const Offset(858, 120), ArrowDirection.right, 2, const Color(0xFF2CD3C1)),
      (const Offset(880, 410), ArrowDirection.right, 1, const Color(0xFFFFC53D)),
      (const Offset(530, 400), ArrowDirection.down, 1, const Color(0xFF8A8CFF)),
      (const Offset(548, 300), ArrowDirection.left, 1, const Color(0xFFFFFFFF)),
    ];
    for (final (pos, dir, len, color) in items) {
      final a = ArrowModel(id: 0, head: const GridPos(0, 0), direction: dir, length: len);
      final back = Offset(-dir.dx.toDouble(), -dir.dy.toDouble());
      // Speed lines behind the arrow.
      final trail = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final perp = Offset(-back.dy, back.dx);
      for (var k = -1; k <= 1; k++) {
        final start = pos + Offset(cell / 2, cell / 2) + back * (cell * (len + 0.2)) + perp * (k * 12.0);
        canvas.drawLine(start, start + back * (40.0 + 25 * (1 - k.abs())), trail);
      }
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      ArrowShape.paint(canvas, a, cell, color: color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstArrows old) => false;
}
