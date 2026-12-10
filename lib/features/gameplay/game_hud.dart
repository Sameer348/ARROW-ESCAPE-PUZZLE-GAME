import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Top bar: back, level/world titles, lives and arrow progress.
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.lives,
    required this.maxLives,
    required this.removed,
    required this.total,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final int lives;
  final int maxLives;
  final int removed;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(children: [
        Row(children: [
          RoundIconButton(
            key: const ValueKey('game-back'),
            icon: Icons.arrow_back_rounded,
            size: 44,
            onTap: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  key: const ValueKey('game-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge),
              Text(subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.textMuted, fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          ),
          LivesIndicator(lives: lives, maxLives: maxLives),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 1 : removed / total),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  backgroundColor: c.gridDot.withValues(alpha: 0.5),
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('$removed / $total',
              key: const ValueKey('game-progress'),
              style: TextStyle(fontWeight: FontWeight.w800, color: c.textMuted, fontSize: 13)),
        ]),
      ]),
    );
  }
}

/// Hearts that pop when a life is lost.
class LivesIndicator extends StatelessWidget {
  const LivesIndicator({super.key, required this.lives, required this.maxLives});
  final int lives;
  final int maxLives;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    return Semantics(
      label: '$lives of $maxLives lives',
      child: Row(
        key: const ValueKey('lives'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < maxLives; i++)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, a) => ScaleTransition(
                scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                child: child,
              ),
              child: Icon(
                i < lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey('heart-$i-${i < lives}'),
                color: i < lives ? c.heart : c.locked,
                size: 26,
              ),
            ),
        ],
      ),
    );
  }
}

/// Bottom toolbar: Undo, Hint, Restart, Pause.
class GameToolbar extends StatelessWidget {
  const GameToolbar({
    super.key,
    required this.hints,
    required this.canUndo,
    required this.canAct,
    required this.onUndo,
    required this.onHint,
    required this.onRestart,
    required this.onPause,
  });

  final int hints;
  final bool canUndo;
  final bool canAct;
  final VoidCallback onUndo;
  final VoidCallback onHint;
  final VoidCallback onRestart;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          RoundIconButton(
            key: const ValueKey('tool-undo'),
            icon: Icons.undo_rounded,
            label: 'Undo',
            size: 54,
            enabled: canUndo,
            onTap: onUndo,
          ),
          RoundIconButton(
            key: const ValueKey('tool-hint'),
            icon: Icons.lightbulb_rounded,
            label: 'Hint',
            badge: '$hints',
            size: 54,
            enabled: canAct,
            onTap: onHint,
          ),
          RoundIconButton(
            key: const ValueKey('tool-restart'),
            icon: Icons.refresh_rounded,
            label: 'Restart',
            size: 54,
            onTap: onRestart,
          ),
          RoundIconButton(
            key: const ValueKey('tool-pause'),
            icon: Icons.pause_rounded,
            label: 'Pause',
            size: 54,
            enabled: canAct,
            onTap: onPause,
          ),
        ],
      ),
    );
  }
}
