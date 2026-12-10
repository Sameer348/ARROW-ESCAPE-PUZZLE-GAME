import 'dart:ui';

import '../../models/arrow_model.dart';

/// Converts touch positions on the board into arrow ids.
class ArrowInputHandler {
  const ArrowInputHandler({
    required this.width,
    required this.height,
    required this.cellSize,
    required this.lookup,
  });

  final int width;
  final int height;
  final double cellSize;

  /// Returns the active arrow at a cell (or null).
  final int? Function(GridPos cell) lookup;

  /// How far (in cells) from a cell centre a near-miss still counts.
  static const double forgiveness = 0.8;

  /// Arrow under [local] (board coordinates). Taps that land in an empty
  /// cell resolve to the nearest arrow cell within [forgiveness], which
  /// makes small boards and thin arrows easy to hit.
  int? arrowAt(Offset local) {
    if (local.dx < 0 || local.dy < 0) return null;
    final cx = local.dx / cellSize;
    final cy = local.dy / cellSize;
    if (cx >= width || cy >= height) return null;
    final exact = lookup(GridPos(cx.floor(), cy.floor()));
    if (exact != null) return exact;

    int? best;
    var bestDist = forgiveness * forgiveness;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final p = GridPos(cx.floor() + dx, cy.floor() + dy);
        if (p.x < 0 || p.y < 0 || p.x >= width || p.y >= height) continue;
        final id = lookup(p);
        if (id == null) continue;
        final ddx = (p.x + 0.5) - cx;
        final ddy = (p.y + 0.5) - cy;
        final d = ddx * ddx + ddy * ddy;
        if (d < bestDist) {
          bestDist = d;
          best = id;
        }
      }
    }
    return best;
  }
}
