import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/arrow_model.dart';
import 'board_animations.dart';

/// Draws a single arrow in board space (1 unit = 1 cell, scaled by [cell]).
class ArrowShape {
  const ArrowShape._();

  /// Paints [arrow] with optional [offsetCells] along its direction.
  static void paint(
    Canvas canvas,
    ArrowModel arrow,
    double cell, {
    required Color color,
    double offsetCells = 0,
    double perpendicularShake = 0,
    double scale = 1,
    double opacity = 1,
    Color? glow,
    double glowStrength = 0,
  }) {
    if (opacity <= 0 || scale <= 0) return;
    final d = arrow.direction;
    final dir = Offset(d.dx.toDouble(), d.dy.toDouble());
    final perp = Offset(-dir.dy, dir.dx);
    Offset center(GridPos p) => Offset((p.x + 0.5) * cell, (p.y + 0.5) * cell);

    final head = center(arrow.head);
    final tail = center(arrow.tail);
    final mid = (head + tail) / 2;
    final shift = dir * (offsetCells * cell) + perp * (perpendicularShake * cell);

    canvas.save();
    canvas.translate(mid.dx + shift.dx, mid.dy + shift.dy);
    if (scale != 1) canvas.scale(scale);
    canvas.translate(-mid.dx, -mid.dy);

    final tip = head + dir * (cell * 0.40);
    final base = head - dir * (cell * 0.04);
    final halfWidth = cell * 0.30;
    final shaftStart = tail - dir * (cell * 0.30);

    final headPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + perp.dx * halfWidth, base.dy + perp.dy * halfWidth)
      ..lineTo(base.dx - perp.dx * halfWidth, base.dy - perp.dy * halfWidth)
      ..close();

    final alpha = opacity.clamp(0.0, 1.0);

    if (glow != null && glowStrength > 0) {
      final glowPaint = Paint()
        ..color = glow.withValues(alpha: 0.55 * glowStrength * alpha)
        ..strokeWidth = cell * 0.62
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.12);
      canvas.drawLine(shaftStart, tip, glowPaint);
    }

    // Soft drop shadow for depth.
    final shadowOffset = Offset(0, cell * 0.06);
    final shadowColor = Color.lerp(color, Colors.black, 0.35)!.withValues(alpha: 0.55 * alpha);
    _drawBody(canvas, shaftStart.translate(shadowOffset.dx, shadowOffset.dy),
        base.translate(shadowOffset.dx, shadowOffset.dy), headPath.shift(shadowOffset), cell, shadowColor);

    _drawBody(canvas, shaftStart, base, headPath, cell, color.withValues(alpha: alpha));

    // Highlight stripe on the shaft.
    if (arrow.length > 1 || cell > 30) {
      final hl = Paint()
        ..color = Colors.white.withValues(alpha: 0.28 * alpha)
        ..strokeWidth = cell * 0.07
        ..strokeCap = StrokeCap.round;
      final off = perp * (-cell * 0.05);
      canvas.drawLine(shaftStart + off + dir * (cell * 0.04), base + off - dir * (cell * 0.08), hl);
    }
    canvas.restore();
  }

  static void _drawBody(Canvas canvas, Offset from, Offset to, Path head, double cell, Color color) {
    final shaft = Paint()
      ..color = color
      ..strokeWidth = cell * 0.26
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, shaft);
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final round = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell * 0.08
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(head, fill);
    canvas.drawPath(head, round);
  }
}

/// Paints the whole board: grid dots, resting arrows and animated arrows.
class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.width,
    required this.height,
    required this.cell,
    required this.arrows,
    required this.colors,
    required this.anim,
  }) : super(repaint: anim);

  final int width;
  final int height;
  final double cell;

  /// Active arrows according to the engine.
  final List<ArrowModel> Function() arrows;
  final GameColors colors;
  final BoardAnimations anim;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);

    final dot = Paint()..color = colors.gridDot;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        canvas.drawCircle(Offset((x + 0.5) * cell, (y + 0.5) * cell), cell * 0.06, dot);
      }
    }

    final active = arrows();
    final n = active.length;
    for (var i = 0; i < n; i++) {
      final a = active[i];
      var color = colors.arrowColor(a.direction);
      var offset = 0.0;
      var shake = 0.0;
      final blocked = anim.blocked;
      if (blocked != null && blocked.arrow.id == a.id) {
        offset = blocked.offset;
        shake = blocked.shake;
        color = Color.lerp(color, colors.blocked, blocked.tint)!;
      } else if (blocked != null && blocked.blockerId == a.id) {
        color = Color.lerp(color, colors.blocked, blocked.blockerFlash)!;
      }
      final isHint = anim.hintId == a.id;
      ArrowShape.paint(
        canvas,
        a,
        cell,
        color: color,
        offsetCells: offset + anim.entryOffset(a.id),
        perpendicularShake: shake,
        scale: anim.entryScale(a.id, i, n),
        opacity: anim.entryOpacity(a.id),
        glow: isHint ? colors.hint : null,
        glowStrength: isHint ? 0.55 + 0.45 * math.sin(anim.hintPhase * math.pi * 2).abs() : 0,
      );
    }

    for (final exit in anim.exits) {
      ArrowShape.paint(
        canvas,
        exit.arrow,
        cell,
        color: colors.arrowColor(exit.arrow.direction),
        offsetCells: exit.offset,
        opacity: exit.opacity,
      );
    }
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.cell != cell || old.colors != colors || old.width != width || old.height != height;
}
