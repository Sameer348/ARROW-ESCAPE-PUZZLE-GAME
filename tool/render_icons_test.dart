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
    // iOS app icons: full-bleed squares (iOS applies its own corner mask).
    const iosIcons = {
      'Icon-App-20x20@1x': 20, 'Icon-App-20x20@2x': 40, 'Icon-App-20x20@3x': 60,
      'Icon-App-29x29@1x': 29, 'Icon-App-29x29@2x': 58, 'Icon-App-29x29@3x': 87,
      'Icon-App-40x40@1x': 40, 'Icon-App-40x40@2x': 80, 'Icon-App-40x40@3x': 120,
      'Icon-App-60x60@2x': 120, 'Icon-App-60x60@3x': 180,
      'Icon-App-76x76@1x': 76, 'Icon-App-76x76@2x': 152, 'Icon-App-83.5x83.5@2x': 167,
      'Icon-App-1024x1024@1x': 1024,
    };
    for (final e in iosIcons.entries) {
      await render('ios/Runner/Assets.xcassets/AppIcon.appiconset/${e.key}.png', e.value,
          const LogoPainter(rounded: false));
    }
    // iOS launch screen logo (128 pt).
    await render('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png', 128, const LogoPainter());
    await render('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png', 256, const LogoPainter());
    await render('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png', 384, const LogoPainter());
    // App Store icon (1024, square) and a rounded preview.
    await render('store/app_store_icon_1024.png', 1024, const LogoPainter(rounded: false));
    await render('store/icon_preview.png', 512, const LogoPainter());
  });
}
