import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

enum PauseAction { resume, restart, home }

enum GameOverAction { retry, home }

/// Shows a dialog with a scale + fade transition.
Future<T?> showGameDialog<T>(BuildContext context, Widget child, {bool dismissible = false}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'dialog',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => child,
    transitionBuilder: (_, a, _, c) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(curved), child: c),
      );
    },
  );
}

/// Card shell shared by all in-game dialogs.
class GameDialogCard extends StatelessWidget {
  const GameDialogCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Material(
              color: c.board,
              borderRadius: BorderRadius.circular(28),
              elevation: 12,
              shadowColor: Colors.black38,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PauseDialog extends StatelessWidget {
  const PauseDialog({super.key, required this.levelTitle});
  final String levelTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(PauseAction.resume);
      },
      child: GameDialogCard(children: [
        Icon(Icons.pause_circle_filled_rounded, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text('Paused', textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
        Text(levelTitle, textAlign: TextAlign.center, style: TextStyle(color: context.gameColors.textMuted)),
        const SizedBox(height: 24),
        GameButton(
          key: const ValueKey('pause-resume'),
          label: 'RESUME',
          icon: Icons.play_arrow_rounded,
          height: 56,
          onTap: () => Navigator.of(context).pop(PauseAction.resume),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const ValueKey('pause-restart'),
          label: 'RESTART',
          icon: Icons.refresh_rounded,
          height: 50,
          colors: const [Color(0xFFFF8A65), Color(0xFFFF6B57)],
          onTap: () => Navigator.of(context).pop(PauseAction.restart),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const ValueKey('pause-home'),
          label: 'HOME',
          icon: Icons.home_rounded,
          height: 50,
          colors: const [Color(0xFF8B87A8), Color(0xFF6E6A88)],
          onTap: () => Navigator.of(context).pop(PauseAction.home),
        ),
      ]),
    );
  }
}

class GameOverDialog extends StatelessWidget {
  const GameOverDialog({super.key, required this.levelTitle, required this.arrowsLeft});
  final String levelTitle;
  final int arrowsLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.gameColors;
    return PopScope(
      canPop: false,
      child: GameDialogCard(children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Icon(Icons.heart_broken_rounded, size: 72, color: c.heart),
        ),
        const SizedBox(height: 8),
        Text('Out of Lives', textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          '$levelTitle · $arrowsLeft ${arrowsLeft == 1 ? 'arrow' : 'arrows'} left',
          textAlign: TextAlign.center,
          style: TextStyle(color: c.textMuted),
        ),
        const SizedBox(height: 8),
        Text(
          'Look along each arrow\'s path before tapping it.',
          textAlign: TextAlign.center,
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        GameButton(
          key: const ValueKey('gameover-retry'),
          label: 'RETRY',
          icon: Icons.refresh_rounded,
          height: 56,
          onTap: () => Navigator.of(context).pop(GameOverAction.retry),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const ValueKey('gameover-home'),
          label: 'HOME',
          icon: Icons.home_rounded,
          height: 50,
          colors: const [Color(0xFF8B87A8), Color(0xFF6E6A88)],
          onTap: () => Navigator.of(context).pop(GameOverAction.home),
        ),
      ]),
    );
  }
}
