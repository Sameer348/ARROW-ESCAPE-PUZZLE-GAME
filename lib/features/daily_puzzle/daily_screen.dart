import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../gameplay/game_screen.dart';

/// Offline daily puzzle hub: today's date, streak and play button.
class DailyScreen extends StatelessWidget {
  const DailyScreen({super.key});

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = context.gameColors;
    final theme = Theme.of(context);
    final now = app.now();
    final done = app.dailyDoneToday;
    final level = app.levels.dailyFor(now);

    Widget tile(IconData icon, Color color, String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: c.board,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.boardBorder),
            ),
            child: Column(children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              Text(label, style: TextStyle(color: c.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        );

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenHeader(title: 'Daily Puzzle'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFB938), Color(0xFFFF6B57)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(children: [
                          const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 40),
                          const SizedBox(height: 8),
                          Text('${now.day} ${_months[now.month - 1]} ${now.year}',
                              key: const ValueKey('daily-date'),
                              style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            '${level.width}×${level.height} board · ${level.arrows.length} arrows',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              done ? 'Completed today ✓' : 'Reward: +${AppConstants.dailyHintReward} hints',
                              key: const ValueKey('daily-status'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      Row(children: [
                        tile(Icons.local_fire_department_rounded, theme.colorScheme.secondary,
                            '${app.currentDailyStreak}', 'Streak'),
                        const SizedBox(width: 12),
                        tile(Icons.emoji_events_rounded, c.star, '${app.progress.bestDailyStreak}', 'Best'),
                        const SizedBox(width: 12),
                        tile(Icons.check_circle_rounded, theme.colorScheme.primary,
                            '${app.progress.dailyCompletedTotal}', 'Solved'),
                      ]),
                      const SizedBox(height: 24),
                      GameButton(
                        key: const ValueKey('daily-play'),
                        label: done ? 'PLAY AGAIN' : 'PLAY TODAY',
                        icon: Icons.play_arrow_rounded,
                        height: 64,
                        onTap: () => Navigator.of(context)
                            .pushNamed(Routes.game, arguments: const GameArgs.daily()),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'A new puzzle is created on your device every day — no internet needed. '
                        'Rewards are given once per day.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textMuted, fontSize: 13),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
