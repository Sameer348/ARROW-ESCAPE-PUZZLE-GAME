import 'package:flutter/material.dart';

import '../../models/arrow_model.dart';

/// Game-specific colours that Material's ColorScheme doesn't cover.
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.board,
    required this.boardBorder,
    required this.gridDot,
    required this.arrowUp,
    required this.arrowDown,
    required this.arrowLeft,
    required this.arrowRight,
    required this.blocked,
    required this.hint,
    required this.heart,
    required this.star,
    required this.locked,
    required this.textMuted,
  });

  final Color backgroundTop;
  final Color backgroundBottom;
  final Color board;
  final Color boardBorder;
  final Color gridDot;
  final Color arrowUp;
  final Color arrowDown;
  final Color arrowLeft;
  final Color arrowRight;
  final Color blocked;
  final Color hint;
  final Color heart;
  final Color star;
  final Color locked;
  final Color textMuted;

  Color arrowColor(ArrowDirection d) => switch (d) {
        ArrowDirection.up => arrowUp,
        ArrowDirection.down => arrowDown,
        ArrowDirection.left => arrowLeft,
        ArrowDirection.right => arrowRight,
      };

  static const light = GameColors(
    backgroundTop: Color(0xFFFFF6EE),
    backgroundBottom: Color(0xFFEFE9FF),
    board: Color(0xFFFFFFFF),
    boardBorder: Color(0xFFE6E0F5),
    gridDot: Color(0xFFD9D3EA),
    arrowUp: Color(0xFFFF6B57),
    arrowDown: Color(0xFF5B5BF0),
    arrowLeft: Color(0xFFF2A007),
    arrowRight: Color(0xFF12A89A),
    blocked: Color(0xFFE5484D),
    hint: Color(0xFFFFC53D),
    heart: Color(0xFFFF4D6A),
    star: Color(0xFFFFB800),
    locked: Color(0xFFB9B4CC),
    textMuted: Color(0xFF6E6A88),
  );

  static const dark = GameColors(
    backgroundTop: Color(0xFF15162E),
    backgroundBottom: Color(0xFF231B45),
    board: Color(0xFF1F2145),
    boardBorder: Color(0xFF2E3163),
    gridDot: Color(0xFF3A3D73),
    arrowUp: Color(0xFFFF7D6B),
    arrowDown: Color(0xFF8A8CFF),
    arrowLeft: Color(0xFFFFB938),
    arrowRight: Color(0xFF2CD3C1),
    blocked: Color(0xFFFF5C63),
    hint: Color(0xFFFFD45C),
    heart: Color(0xFFFF5C7A),
    star: Color(0xFFFFC53D),
    locked: Color(0xFF4D4F7E),
    textMuted: Color(0xFFA4A3C7),
  );

  @override
  GameColors copyWith() => this;

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return GameColors(
      backgroundTop: l(backgroundTop, other.backgroundTop),
      backgroundBottom: l(backgroundBottom, other.backgroundBottom),
      board: l(board, other.board),
      boardBorder: l(boardBorder, other.boardBorder),
      gridDot: l(gridDot, other.gridDot),
      arrowUp: l(arrowUp, other.arrowUp),
      arrowDown: l(arrowDown, other.arrowDown),
      arrowLeft: l(arrowLeft, other.arrowLeft),
      arrowRight: l(arrowRight, other.arrowRight),
      blocked: l(blocked, other.blocked),
      hint: l(hint, other.hint),
      heart: l(heart, other.heart),
      star: l(star, other.star),
      locked: l(locked, other.locked),
      textMuted: l(textMuted, other.textMuted),
    );
  }
}

extension GameColorsX on BuildContext {
  GameColors get gameColors => Theme.of(this).extension<GameColors>()!;
}

class AppTheme {
  const AppTheme._();

  static const Color brand = Color(0xFF5B4BFF);
  static const Color brandAccent = Color(0xFFFF6B57);

  static ThemeData light() => _build(Brightness.light, GameColors.light);
  static ThemeData dark() => _build(Brightness.dark, GameColors.dark);

  static ThemeData _build(Brightness brightness, GameColors colors) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
      primary: isDark ? const Color(0xFF8C80FF) : brand,
      secondary: brandAccent,
      surface: colors.board,
    );
    final text = Typography.material2021(platform: TargetPlatform.android)
        .black
        .apply(
          bodyColor: isDark ? const Color(0xFFF1F0FF) : const Color(0xFF1E1B3A),
          displayColor: isDark ? const Color(0xFFF1F0FF) : const Color(0xFF1E1B3A),
        );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.backgroundTop,
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.6),
      ),
      extensions: [colors],
      dialogTheme: DialogThemeData(
        backgroundColor: colors.board,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : null),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      }),
    );
  }
}
