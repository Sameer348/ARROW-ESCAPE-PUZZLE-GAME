import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/pressable.dart';
import '../../models/world_model.dart';
import '../../services/storage/progress_data.dart';
import '../gameplay/game_screen.dart';

/// World tabs plus a scrollable 100-level grid for the selected world.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key, this.initialWorld});
  final int? initialWorld;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late int _world = (widget.initialWorld ?? 1).clamp(1, kWorldCount);
  final ScrollController _tabs = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_tabs.hasClients) {
        _tabs.jumpTo(((_world - 1) * 118.0 - 40).clamp(0, _tabs.position.maxScrollExtent));
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  static const List<Color> worldColors = [
    Color(0xFF14B8A6),
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFF6C5CFF),
    Color(0xFF8B5CF6),
    Color(0xFFD946EF),
    Color(0xFFFF6B57),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF1E1B3A),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.progress;
    final world = kWorlds[_world - 1];
    final c = context.gameColors;
    final accent = worldColors[_world - 1];

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            ScreenHeader(
              title: 'Levels',
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star_rounded, color: c.star),
                Text(' ${p.totalStars}', style: const TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ),
            SizedBox(
              height: 64,
              child: ListView.separated(
                key: const ValueKey('world-tabs'),
                controller: _tabs,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: kWorldCount,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final w = kWorlds[i];
                  final selected = w.id == _world;
                  final unlocked = p.isUnlocked(w.firstLevel);
                  return Pressable(
                    key: ValueKey('world-tab-${w.id}'),
                    onTap: () => setState(() => _world = w.id),
                    semanticLabel: 'World ${w.id} ${w.name}',
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 110,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: selected ? worldColors[i] : c.board,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: selected ? worldColors[i] : c.boardBorder),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              if (!unlocked)
                                Icon(Icons.lock_rounded, size: 12, color: selected ? Colors.white : c.locked),
                              Text(' World ${w.id}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: selected ? Colors.white70 : c.textMuted)),
                            ]),
                          ),
                          FittedBox(
                            child: Text(w.name,
                                style: TextStyle(
                                    fontWeight: FontWeight.w900, color: selected ? Colors.white : null)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _WorldHeader(world: world, progress: p, accent: accent),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _LevelGrid(
                  key: ValueKey('grid-${world.id}'),
                  world: world,
                  progress: p,
                  accent: accent,
                  onOpen: (id) => Navigator.of(context)
                      .pushNamed(Routes.game, arguments: GameArgs.campaign(id)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _WorldHeader extends StatelessWidget {
  const _WorldHeader({required this.world, required this.progress, required this.accent});
  final WorldModel world;
  final ProgressData progress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final done = progress.completedInWorld(world);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.board.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.boardBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('World ${world.id} · ${world.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Icon(Icons.star_rounded, size: 18, color: c.star),
            Text(' ${progress.starsInWorld(world)}/${kLevelsPerWorld * 3}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          Text(world.tagline, style: TextStyle(color: c.textMuted, fontSize: 12)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: done / kLevelsPerWorld,
              minHeight: 8,
              color: accent,
              backgroundColor: c.gridDot.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 4),
          Text('$done of $kLevelsPerWorld completed',
              key: ValueKey('world-progress-${world.id}'),
              style: TextStyle(color: c.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _LevelGrid extends StatelessWidget {
  const _LevelGrid({
    super.key,
    required this.world,
    required this.progress,
    required this.accent,
    required this.onOpen,
  });

  final WorldModel world;
  final ProgressData progress;
  final Color accent;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = (constraints.maxWidth / 72).floor().clamp(4, 8);
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.86,
        ),
        itemCount: kLevelsPerWorld,
        itemBuilder: (context, i) {
          final id = world.firstLevel + i;
          return _LevelTile(
            levelId: id,
            number: i + 1,
            unlocked: progress.isUnlocked(id),
            stars: progress.stars[id] ?? 0,
            isNext: id == progress.nextLevel,
            accent: accent,
            onTap: () => onOpen(id),
          );
        },
      );
    });
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.levelId,
    required this.number,
    required this.unlocked,
    required this.stars,
    required this.isNext,
    required this.accent,
    required this.onTap,
  });

  final int levelId;
  final int number;
  final bool unlocked;
  final int stars;
  final bool isNext;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gameColors;
    final completed = stars > 0;
    final bg = !unlocked
        ? c.board.withValues(alpha: 0.5)
        : completed
            ? accent
            : c.board;
    final fg = completed ? Colors.white : (unlocked ? null : c.locked);
    return Pressable(
      key: ValueKey('level-tile-$levelId'),
      enabled: unlocked,
      onTap: onTap,
      semanticLabel: unlocked ? 'Level $levelId, $stars stars' : 'Level $levelId locked',
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isNext ? accent : c.boardBorder,
            width: isNext ? 2.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!unlocked)
              Icon(Icons.lock_rounded, color: c.locked, size: 22)
            else
              FittedBox(
                child: Text('$number',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: fg)),
              ),
            const SizedBox(height: 2),
            if (unlocked)
              FittedBox(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 13,
                        color: i < stars ? (completed ? Colors.white : c.star) : (completed ? Colors.white54 : c.locked),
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
