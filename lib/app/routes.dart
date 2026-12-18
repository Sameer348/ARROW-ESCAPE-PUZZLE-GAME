import 'package:flutter/material.dart';

import '../features/daily_puzzle/daily_screen.dart';
import '../features/gameplay/game_screen.dart';
import '../features/home/home_screen.dart';
import '../features/levels/level_select_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/terms_screen.dart';

class Routes {
  const Routes._();

  static const String home = '/';
  static const String levels = '/levels';
  static const String game = '/game';
  static const String daily = '/daily';
  static const String settings = '/settings';
  static const String privacy = '/privacy';
  static const String terms = '/terms';

  static Route<dynamic> onGenerateRoute(RouteSettings s) {
    switch (s.name) {
      case home:
        return _fade(s, const HomeScreen());
      case levels:
        return _slide(s, LevelSelectScreen(initialWorld: s.arguments as int?));
      case game:
        return _levelTransition(s, GameScreen(args: s.arguments! as GameArgs));
      case daily:
        return _slide(s, const DailyScreen());
      case settings:
        return _slide(s, const SettingsScreen());
      case privacy:
        return _slide(s, const PrivacyScreen());
      case terms:
        return _slide(s, const TermsScreen());
    }
    return _fade(s, const HomeScreen());
  }

  static PageRoute<T> _fade<T>(RouteSettings s, Widget child) => PageRouteBuilder<T>(
        settings: s,
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => child,
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      );

  static PageRoute<T> _slide<T>(RouteSettings s, Widget child) => PageRouteBuilder<T>(
        settings: s,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => child,
        transitionsBuilder: (_, a, _, c) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(curved),
              child: c,
            ),
          );
        },
      );

  /// Zoom-and-fade used when entering a level.
  static PageRoute<T> _levelTransition<T>(RouteSettings s, Widget child) => PageRouteBuilder<T>(
        settings: s,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => child,
        transitionsBuilder: (_, a, _, c) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutBack);
          return FadeTransition(
            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: Tween(begin: 0.92, end: 1.0).animate(curved),
              child: c,
            ),
          );
        },
      );
}
