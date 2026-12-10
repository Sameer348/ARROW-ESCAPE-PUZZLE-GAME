import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Original game mark: four chunky arrows bursting out of a central block in
/// a pinwheel, on a warm sunset gradient with soft rays. Also used to render
/// the launcher icons (see tool/render_icons_test.dart).
class LogoPainter extends CustomPainter {
  const LogoPainter({
    this.background = true,
    this.foregroundScale = 1,
    this.rounded = true,
  });

  /// Draw the gradient tile (false for the Android adaptive foreground).
  final bool background;

  /// Shrinks the artwork towards the centre (adaptive icon safe zone).
  final double foregroundScale;

  /// Rounded tile corners. iOS icons must be full squares (the system masks
  /// them), so the iOS renderer turns this off.
  final bool rounded;

  static const Color sunTop = Color(0xFFFFD36B);
  static const Color sunMid = Color(0xFFFF8A3D);
  static const Color sunEdge = Color(0xFFE93D6E);
  static const Color ink = Color(0xFF3B1A6E);
  static const Color extrude = Color(0xFF9E2456);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size(s, s);
    final center = Offset(s / 2, s / 2);

    if (background) {
      final tile = rounded
          ? RRect.fromRectAndRadius(rect, Radius.circular(s * 0.225))
          : RRect.fromRectAndRadius(rect, Radius.zero);
      canvas.save();
      canvas.clipRRect(tile);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.35),
            radius: 1.05,
            colors: [sunTop, sunMid, sunEdge],
            stops: [0.0, 0.5, 1.0],
          ).createShader(rect),
      );
      // Soft sun rays.
      final ray = Paint()..color = Colors.white.withValues(alpha: 0.10);
      for (var i = 0; i < 12; i += 2) {
        final a0 = i * math.pi / 6;
        final a1 = a0 + math.pi / 6;
        final path = Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + math.cos(a0) * s, center.dy + math.sin(a0) * s)
          ..lineTo(center.dx + math.cos(a1) * s, center.dy + math.sin(a1) * s)
          ..close();
        canvas.drawPath(path, ray);
      }
      canvas.restore();
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(foregroundScale);

    // Four arrows, each rotated 90° further: a pinwheel bursting outwards.
    for (var k = 0; k < 4; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / 2 - math.pi / 2);
      final arrow = _arrowPath(s);
      canvas.drawPath(arrow.shift(Offset(0, s * 0.035).rotateBy(-(k * math.pi / 2 - math.pi / 2))),
          Paint()..color = extrude.withValues(alpha: 0.85));
      canvas.drawPath(arrow, Paint()..color = Colors.white);
      canvas.restore();
    }

    // Central block the arrows escape from.
    final block = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, s * 0.012), width: s * 0.2, height: s * 0.2),
      Radius.circular(s * 0.055),
    );
    canvas.drawRRect(block.shift(Offset(0, s * 0.025)), Paint()..color = extrude.withValues(alpha: 0.85));
    canvas.drawRRect(block, Paint()..color = ink);
    canvas.drawCircle(Offset(-s * 0.035, -s * 0.025), s * 0.022, Paint()..color = Colors.white.withValues(alpha: 0.35));
    canvas.restore();
  }

  /// An arrow pointing along +x, offset sideways (+y) so four of them swirl.
  Path _arrowPath(double s) {
    final w = s * 0.13; // shaft thickness
    final tail = s * 0.16;
    final neck = s * 0.31;
    final tip = s * 0.43;
    final hw = s * 0.125; // head half width
    final y = s * 0.085; // sideways offset for the swirl
    final r = w / 2;
    return Path()
      ..moveTo(tail + r, y - w / 2)
      ..lineTo(neck, y - w / 2)
      ..lineTo(neck, y - hw)
      ..lineTo(tip, y)
      ..lineTo(neck, y + hw)
      ..lineTo(neck, y + w / 2)
      ..lineTo(tail + r, y + w / 2)
      ..arcToPoint(Offset(tail + r, y - w / 2), radius: Radius.circular(r))
      ..close();
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.background != background || old.foregroundScale != foregroundScale || old.rounded != rounded;
}

extension on Offset {
  Offset rotateBy(double angle) {
    final c = math.cos(angle), s = math.sin(angle);
    return Offset(dx * c - dy * s, dx * s + dy * c);
  }
}

class GameLogo extends StatelessWidget {
  const GameLogo({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.225),
        boxShadow: [
          BoxShadow(
            color: LogoPainter.sunEdge.withValues(alpha: 0.35),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(size: Size.square(size), painter: const LogoPainter()),
    );
  }
}
