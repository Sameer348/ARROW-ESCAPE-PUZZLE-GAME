import 'package:flutter/material.dart';

/// Original game mark: a rounded tile with a 3x3 dot grid and three arrows,
/// one of them escaping through the tile edge. Also used to render the
/// launcher icon (see tool/render_icon_test.dart).
class LogoPainter extends CustomPainter {
  const LogoPainter({this.background = true, this.foregroundScale = 1});

  /// Draw the gradient tile (false for the adaptive-icon foreground layer).
  final bool background;

  /// Shrinks the artwork towards the centre (adaptive icon safe zone).
  final double foregroundScale;

  static const Color tileTop = Color(0xFF6C5CFF);
  static const Color tileBottom = Color(0xFF3F2FD9);
  static const Color coral = Color(0xFFFF6B57);
  static const Color teal = Color(0xFF2CD3C1);
  static const Color amber = Color(0xFFFFC53D);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size(s, s);
    if (background) {
      final tile = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.23));
      canvas.drawRRect(
        tile,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tileTop, tileBottom],
          ).createShader(rect),
      );
    }

    canvas.save();
    canvas.translate(s / 2, s / 2);
    canvas.scale(foregroundScale);
    canvas.translate(-s / 2, -s / 2);

    final cell = s * 0.22;
    final origin = Offset(s / 2 - cell * 1.5, s / 2 - cell * 1.5);
    Offset c(double x, double y) => origin + Offset((x + 0.5) * cell, (y + 0.5) * cell);

    final dot = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (var y = 0; y < 3; y++) {
      for (var x = 0; x < 3; x++) {
        canvas.drawCircle(c(x.toDouble(), y.toDouble()), cell * 0.08, dot);
      }
    }

    // Long amber arrow pointing up on the left column.
    _arrow(canvas, c(0, 2.1), c(0, 0.15), cell, amber);
    // Teal arrow pointing down, middle.
    _arrow(canvas, c(1, 0.4), c(1, 1.3), cell, teal);
    // Coral arrow escaping right through the edge (the hero arrow).
    _arrow(canvas, c(1.4, 2), c(2.95, 2), cell, coral);
    canvas.restore();
  }

  void _arrow(Canvas canvas, Offset from, Offset to, double cell, Color color) {
    final dir = (to - from) / (to - from).distance;
    final perp = Offset(-dir.dy, dir.dx);
    final tip = to + dir * (cell * 0.35);
    final base = to - dir * (cell * 0.12);
    final hw = cell * 0.34;

    void draw(Offset shift, Color col) {
      final shaft = Paint()
        ..color = col
        ..strokeWidth = cell * 0.3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(from + shift, base + shift, shaft);
      final head = Path()
        ..moveTo(tip.dx + shift.dx, tip.dy + shift.dy)
        ..lineTo(base.dx + perp.dx * hw + shift.dx, base.dy + perp.dy * hw + shift.dy)
        ..lineTo(base.dx - perp.dx * hw + shift.dx, base.dy - perp.dy * hw + shift.dy)
        ..close();
      canvas.drawPath(head, Paint()..color = col);
      canvas.drawPath(
          head,
          Paint()
            ..color = col
            ..style = PaintingStyle.stroke
            ..strokeWidth = cell * 0.1
            ..strokeJoin = StrokeJoin.round);
    }

    draw(Offset(0, cell * 0.08), Colors.black.withValues(alpha: 0.22));
    draw(Offset.zero, color);
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.background != background || old.foregroundScale != foregroundScale;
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
        borderRadius: BorderRadius.circular(size * 0.23),
        boxShadow: [
          BoxShadow(
            color: LogoPainter.tileBottom.withValues(alpha: 0.35),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(size: Size.square(size), painter: const LogoPainter()),
    );
  }
}
