import 'dart:convert';
import 'dart:io';

import 'package:arrowpuzzle/app/app.dart';
import 'package:arrowpuzzle/app/app_controller.dart';
import 'package:arrowpuzzle/game/levels/level_manager.dart';
import 'package:arrowpuzzle/models/level_model.dart';
import 'package:arrowpuzzle/services/storage/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Creates an AppController backed by in-memory SharedPreferences.
Future<AppController> makeApp({
  Map<String, Object> prefs = const {},
  DateTime Function()? clock,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final storage = await StorageService.open();
  return AppController(storage: storage, levels: LevelManager(), clock: clock);
}

/// Reads a campaign level straight from the asset files (for tests).
LevelModel readLevel(int id) {
  final world = (id - 1) ~/ 100 + 1;
  final f = File('assets/levels/world_${world.toString().padLeft(2, '0')}.json');
  final data = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return LevelModel.fromJson((data['levels'] as List)[(id - 1) % 100] as Map<String, dynamic>);
}

/// Sets a phone-sized test surface (logical [width] x [height]).
void usePhone(WidgetTester tester, {double width = 390, double height = 844}) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = Size(width * 3, height * 3);
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(WidgetTester tester, AppController app) async {
  await tester.pumpWidget(ArrowEscapeApp(controller: app));
  await tester.pumpAndSettle();
}

/// Taps the head cell of [arrowId] on the visible puzzle board.
Future<void> tapArrow(WidgetTester tester, LevelModel level, int arrowId) async {
  final rect = tester.getRect(find.byKey(const ValueKey('puzzle-board')));
  final cell = rect.width / level.width;
  final head = level.arrows[arrowId].head;
  await tester.tapAt(rect.topLeft + Offset((head.x + 0.5) * cell, (head.y + 0.5) * cell));
  await pumpFrames(tester, const Duration(milliseconds: 700));
}

/// Pumps real-looking 16 ms frames (the board clamps large frame gaps, so a
/// single long pump would not finish an animation).
Future<void> pumpFrames(WidgetTester tester, Duration total) async {
  for (var t = 0; t < total.inMilliseconds; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Plays [level] to completion using its stored solution.
Future<void> solveOnBoard(WidgetTester tester, LevelModel level) async {
  for (final id in level.solution) {
    await tapArrow(tester, level, id);
  }
  await pumpFrames(tester, const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}
