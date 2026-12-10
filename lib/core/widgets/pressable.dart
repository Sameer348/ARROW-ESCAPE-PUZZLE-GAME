import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../services/audio/audio_service.dart';

/// Wraps a child with a springy press-scale animation, click sound and
/// haptic tick. Used by every button in the game.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.enabled = true,
    this.sound = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final bool sound;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _scale = Tween(begin: 1.0, end: 0.93)
      .animate(CurvedAnimation(parent: _c, curve: Curves.easeOut, reverseCurve: Curves.elasticOut));

  bool get _active => widget.enabled && widget.onTap != null;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    if (!_active) return;
    final app = AppScope.read(context);
    if (widget.sound) app.audio.play(Sfx.click);
    app.haptics.selection();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _active,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _active ? (_) => _c.forward() : null,
        onTapUp: _active ? (_) => _c.reverse() : null,
        onTapCancel: _active ? () => _c.reverse() : null,
        onTap: _active ? _tap : null,
        child: ScaleTransition(
          scale: _scale,
          child: Opacity(opacity: _active ? 1 : 0.45, child: widget.child),
        ),
      ),
    );
  }
}
