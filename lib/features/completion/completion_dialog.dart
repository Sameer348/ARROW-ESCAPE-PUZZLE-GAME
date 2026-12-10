import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/audio/audio_service.dart';
import '../gameplay/game_dialogs.dart';

enum CompletionAction { next, replay, home }

/// Victory screen: confetti, animated stars and stats.
class CompletionDialog extends StatefulWidget {
  const CompletionDialog({
    super.key,
    required this.title,
    required this.levelLabel,
    required this.reward,
    required this.moves,
    required this.par,
    required this.hasNext,
    this.isDaily = false,
  });

  final String title;
  final String levelLabel;
  final CompletionReward reward;
  final int moves;
  final int par;
  final bool hasNext;
  final bool isDaily;

  @override
  State<CompletionDialog> createState() => _CompletionDialogState();
}

class _CompletionDialogState extends State<CompletionDialog> with TickerProviderStateMixin {
  late final AnimationController _confetti =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final AnimationController _stars =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final List<_Particle> _particles = _makeParticles();
  int _starsSounded = 0;

  @override
  void initState() {
    super.initState();
    _stars.addListener(_starSound);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _stars.forward();
    });
  }

  void _starSound() {
    // One "ding" as each earned star lands.
    final landed = (_stars.value * 3).floor().clamp(0, widget.reward.stars);
    if (landed > _starsSounded) {
      _starsSounded = landed;
      AppScope.read(context).audio.play(Sfx.star);
    }
  }

  List<_Particle> _makeParticles() {
    final r = math.Random(7);
    return List.generate(60, (i) {
      return _Particle(
        x: r.nextDouble(),
        delay: r.nextDouble() * 0.3,
        speed: 0.6 + r.nextDouble() * 0.6,
        drift: (r.nextDouble() - 0.5) * 0.3,
        spin: r.nextDouble() * 6,
        size: 5 + r.nextDouble() * 6,
        color: const [
          Color(0xFFFF6B57),
          Color(0xFF14B8A6),
          Color(0xFF6C5CFF),
          Color(0xFFFFC53D),
          Color(0xFFFF4D9A),
        ][i % 5],
      );
    });
  }

  @override
  void dispose() {
    _stars.removeListener(_starSound);
    _confetti.dispose();
    _stars.dispose();
    super.dispose();
  }

  Widget _star(int index) {
    final earned = index < widget.reward.stars;
    final c = context.gameColors;
    final anim = CurvedAnimation(
      parent: _stars,
      curve: Interval(index / 3, (index + 1) / 3, curve: Curves.elasticOut),
    );
    final size = index == 1 ? 64.0 : 50.0;
    return Padding(
      padding: EdgeInsets.only(bottom: index == 1 ? 14 : 0),
      child: Stack(alignment: Alignment.center, children: [
        Icon(Icons.star_rounded, size: size, color: c.locked.withValues(alpha: 0.5)),
        if (earned)
          ScaleTransition(
            scale: anim,
            child: Icon(Icons.star_rounded, size: size, color: c.star),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.gameColors;
    final r = widget.reward;

    Widget statRow(String label, String value, {Key? key}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(label, style: TextStyle(color: c.textMuted, fontWeight: FontWeight.w600))),
            Text(value, key: key, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        );

    return PopScope(
      canPop: false,
      child: Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _confetti,
              builder: (_, _) => CustomPaint(painter: _ConfettiPainter(_particles, _confetti.value)),
            ),
          ),
        ),
        GameDialogCard(children: [
          Text(widget.title,
              key: const ValueKey('completion-title'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium),
          Text(widget.levelLabel, textAlign: TextAlign.center, style: TextStyle(color: c.textMuted)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [_star(0), _star(1), _star(2)],
          ),
          const SizedBox(height: 16),
          statRow('Moves used', '${widget.moves}  (par ${widget.par})'),
          statRow('Score', '${r.score}', key: const ValueKey('completion-score')),
          if (!widget.isDaily) statRow('Best score', '${r.bestScore}'),
          if (widget.isDaily && r.dailyStreak != null) statRow('Daily streak', '${r.dailyStreak} 🔥'),
          if (r.isNewBest && !r.firstCompletion)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('New best score!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.secondary, fontWeight: FontWeight.w800)),
            ),
          if (r.hintsEarned > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('+${r.hintsEarned} hint${r.hintsEarned > 1 ? 's' : ''} earned',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.star, fontWeight: FontWeight.w800)),
            ),
          const SizedBox(height: 20),
          if (widget.hasNext) ...[
            GameButton(
              key: const ValueKey('completion-next'),
              label: 'NEXT LEVEL',
              icon: Icons.arrow_forward_rounded,
              height: 56,
              onTap: () => Navigator.of(context).pop(CompletionAction.next),
            ),
            const SizedBox(height: 12),
          ],
          Row(children: [
            Expanded(
              child: GameButton(
                key: const ValueKey('completion-replay'),
                label: 'REPLAY',
                icon: Icons.replay_rounded,
                height: 50,
                colors: const [Color(0xFFFF8A65), Color(0xFFFF6B57)],
                onTap: () => Navigator.of(context).pop(CompletionAction.replay),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GameButton(
                key: const ValueKey('completion-home'),
                label: 'HOME',
                icon: Icons.home_rounded,
                height: 50,
                colors: const [Color(0xFF8B87A8), Color(0xFF6E6A88)],
                onTap: () => Navigator.of(context).pop(CompletionAction.home),
              ),
            ),
          ]),
        ]),
      ]),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.spin,
    required this.size,
    required this.color,
  });
  final double x, delay, speed, drift, spin, size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final y = -20 + local * p.speed * (size.height + 40);
      final x = (p.x + p.drift * local + math.sin(local * 8 + p.spin) * 0.02) * size.width;
      final paint = Paint()..color = p.color.withValues(alpha: (1 - local).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin + local * 10);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
