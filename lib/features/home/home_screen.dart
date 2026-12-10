import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/logo.dart';
import '../../models/world_model.dart';
import '../gameplay/game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.6);
    final anim = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.progress;
    final c = context.gameColors;
    final theme = Theme.of(context);
    final next = p.nextLevel;
    final world = worldForLevel(next);
    final worldDone = p.completedInWorld(world);
    final session = p.session;

    void play(int levelId) =>
        Navigator.of(context).pushNamed(Routes.game, arguments: GameArgs.campaign(levelId));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final compact = constraints.maxHeight < 640;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _staggered(0, Center(child: GameLogo(size: compact ? 84 : 112))),
                        SizedBox(height: compact ? 12 : 20),
                        _staggered(
                          1,
                          Column(children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Arrow Escape',
                                  style: theme.textTheme.headlineLarge?.copyWith(fontSize: 38)),
                            ),
                            Text('PUZZLE',
                                style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.secondary, letterSpacing: 8, fontSize: 15)),
                          ]),
                        ),
                        SizedBox(height: compact ? 16 : 24),
                        _staggered(2, _StatsCard(
                          completed: p.completedCount,
                          stars: p.totalStars,
                          worldName: world.name,
                          worldId: world.id,
                          worldProgress: worldDone / kLevelsPerWorld,
                          worldDone: worldDone,
                        )),
                        SizedBox(height: compact ? 16 : 24),
                        _staggered(3, GameButton(
                          key: const ValueKey('home-play'),
                          label: 'PLAY',
                          subtitle: 'Level $next',
                          icon: Icons.play_arrow_rounded,
                          height: compact ? 64 : 72,
                          colors: const [Color(0xFF6C5CFF), Color(0xFF4A38E8)],
                          onTap: () => play(next),
                        )),
                        const SizedBox(height: 12),
                        _staggered(4, GameButton(
                          key: const ValueKey('home-continue'),
                          label: 'CONTINUE',
                          subtitle: session != null
                              ? 'Resume level ${session.levelId}'
                              : 'Next unlocked: level $next',
                          icon: Icons.fast_forward_rounded,
                          height: 56,
                          colors: const [Color(0xFF14B8A6), Color(0xFF0E9384)],
                          onTap: () {
                            if (session != null) {
                              Navigator.of(context).pushNamed(Routes.game,
                                  arguments: GameArgs.campaign(session.levelId, resume: true));
                            } else {
                              play(next);
                            }
                          },
                        )),
                        const SizedBox(height: 12),
                        _staggered(5, Row(children: [
                          Expanded(
                            child: GameButton(
                              key: const ValueKey('home-levels'),
                              label: 'LEVELS',
                              icon: Icons.grid_view_rounded,
                              height: 54,
                              colors: const [Color(0xFFFF8A65), Color(0xFFFF6B57)],
                              onTap: () => Navigator.of(context)
                                  .pushNamed(Routes.levels, arguments: world.id),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GameButton(
                              key: const ValueKey('home-daily'),
                              label: 'DAILY',
                              icon: Icons.today_rounded,
                              height: 54,
                              colors: const [Color(0xFFFFB938), Color(0xFFF29A07)],
                              onTap: () => Navigator.of(context).pushNamed(Routes.daily),
                            ),
                          ),
                        ])),
                        const SizedBox(height: 12),
                        _staggered(6, GameButton(
                          key: const ValueKey('home-settings'),
                          label: 'SETTINGS',
                          icon: Icons.settings_rounded,
                          height: 50,
                          colors: [c.textMuted, Color.lerp(c.textMuted, Colors.black, 0.2)!],
                          onTap: () => Navigator.of(context).pushNamed(Routes.settings),
                        )),
                        const SizedBox(height: 16),
                        Text(
                          'v${AppConstants.appVersion} · Offline · No ads',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.completed,
    required this.stars,
    required this.worldName,
    required this.worldId,
    required this.worldProgress,
    required this.worldDone,
  });

  final int completed;
  final int stars;
  final String worldName;
  final int worldId;
  final double worldProgress;
  final int worldDone;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final scheme = Theme.of(context).colorScheme;
    Widget stat(IconData icon, Color color, String value, String label) => Expanded(
          child: Column(children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 4),
              Flexible(
                child: Text(value,
                    key: ValueKey('stat-$label'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              ),
            ]),
            Text(label, maxLines: 1, style: TextStyle(fontSize: 11, color: c.textMuted, fontWeight: FontWeight.w600)),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.board.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.boardBorder),
      ),
      child: Column(children: [
        Row(children: [
          stat(Icons.check_circle_rounded, scheme.primary, '$completed', 'Levels'),
          stat(Icons.star_rounded, c.star, '$stars', 'Stars'),
          stat(Icons.public_rounded, scheme.secondary, '$worldId/10', 'World'),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: Text('World $worldId · $worldName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Text('$worldDone/$kLevelsPerWorld', style: TextStyle(color: c.textMuted, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: worldProgress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 10,
              backgroundColor: c.gridDot.withValues(alpha: 0.5),
              color: scheme.primary,
            ),
          ),
        ),
      ]),
    );
  }
}
