// Renders the launcher icons, splash images and store icon from LogoPainter.
//
// Usage: flutter test tool/render_icons_test.dart
// (Runs as a test so it can use Flutter's real canvas to encode PNGs.)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrowpuzzle/core/widgets/logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> render(String path, int size, CustomPainter painter, {Color? background, double inset = 0}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (background != null) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()), Paint()..color = background);
  }
  final art = size * (1 - inset * 2);
  canvas.translate(size * inset, size * inset);
  painter.paint(canvas, Size.square(art));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('render icons', () async {
    const res = 'android/app/src/main/res';
    const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
    for (final e in densities.entries) {
      final legacy = (48 * e.value).round();
      final adaptive = (108 * e.value).round();
      // Legacy icons: full tile with a small margin.
      await render('$res/mipmap-${e.key}/ic_launcher.png', legacy, const LogoPainter(), inset: 0.04);
      await render('$res/mipmap-${e.key}/ic_launcher_round.png', legacy, const LogoPainter(), inset: 0.04);
      // Adaptive foreground: artwork only, inside the 66dp safe zone.
      await render('$res/mipmap-${e.key}/ic_launcher_foreground.png', adaptive,
          const LogoPainter(background: false, foregroundScale: 0.78), inset: 0.0);
    }
    // Splash images (density independent).
    await render('$res/drawable-nodpi/splash_logo.png', 384, const LogoPainter());
    await render('$res/drawable-nodpi/splash_icon.png', 432, const LogoPainter(), inset: 0.21);
    // Play Store listing icon.
    await render('store/icon_512.png', 512, const LogoPainter(), background: const Color(0xFF4A38E8));
    await render('store/icon_preview.png', 512, const LogoPainter());
  });
}
