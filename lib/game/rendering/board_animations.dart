import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../../models/arrow_model.dart';

/// An arrow sliding off the board.
class ExitAnim {
  ExitAnim(this.arrow, int pathLength)
      : travel = pathLength + arrow.length + 0.8,
        duration = (0.16 + 0.022 * (pathLength + arrow.length)).clamp(0.16, 0.38);

  final ArrowModel arrow;
  final double travel; // cells
  final double duration; // seconds
  double t = 0;

  double get offset => Curves.easeInCubic.transform(t.clamp(0.0, 1.0)) * travel;
  double get opacity => t < 0.75 ? 1 : ((1 - t) / 0.25).clamp(0.0, 1.0);
  bool get done => t >= 1;
}

/// An arrow bumping into its blocker, bouncing back and shaking.
class BlockedAnim {
  BlockedAnim(this.arrow, this.blockerId, int freeSteps) : bump = freeSteps + 0.22;

  final ArrowModel arrow;
  final int blockerId;
  final double bump;
  static const double duration = 0.5;
  double t = 0;

  double get offset {
    if (t < 0.3) return Curves.easeIn.transform(t / 0.3) * bump;
    if (t < 0.55) return bump * (1 - Curves.easeOut.transform((t - 0.3) / 0.25));
    return 0;
  }

  double get shake {
    if (t < 0.55) return 0;
    final local = (t - 0.55) / 0.45;
    return math.sin(local * math.pi * 6) * 0.09 * (1 - local);
  }

  double get tint => t < 0.3 ? t / 0.3 : (t < 0.8 ? 1 : (1 - t) / 0.2);
  double get blockerFlash => (1 - (t - 0.32).abs() / 0.28).clamp(0.0, 1.0);
  bool get done => t >= 1;
}

/// All presentational animation state of the board, advanced by one ticker.
/// Painting listens to this notifier, so only the board repaints.
class BoardAnimations extends ChangeNotifier {
  final List<ExitAnim> exits = [];
  BlockedAnim? blocked;
  int? hintId;
  double hintPhase = 0;

  /// The hint pulses for this long, then stays highlighted without animating.
  static const double hintPulseSeconds = 6;
  double _hintElapsed = 0;

  double _intro = 1;
  static const double introDuration = 0.6;
  final Map<int, double> _restoring = {};

  VoidCallback? onMoveFinished;

  bool get isIdle =>
      exits.isEmpty &&
      blocked == null &&
      _intro >= 1 &&
      _restoring.isEmpty &&
      (hintId == null || _hintElapsed >= hintPulseSeconds);

  void startIntro() {
    _intro = 0;
    _restoring.clear();
    exits.clear();
    blocked = null;
    notifyListeners();
  }

  void addExit(ArrowModel arrow, int pathLength) {
    exits.add(ExitAnim(arrow, pathLength));
    notifyListeners();
  }

  void setBlocked(ArrowModel arrow, int blockerId, int freeSteps) {
    blocked = BlockedAnim(arrow, blockerId, freeSteps);
    notifyListeners();
  }

  void restore(Iterable<int> ids) {
    for (final id in ids) {
      _restoring[id] = 0;
    }
    notifyListeners();
  }

  void setHint(int? id) {
    hintId = id;
    hintPhase = 0;
    _hintElapsed = 0;
    notifyListeners();
  }

  /// Advances everything by [dt] seconds.
  void tick(double dt) {
    var finishedMove = false;
    if (_intro < 1) _intro = math.min(1, _intro + dt / introDuration);
    for (final key in _restoring.keys.toList()) {
      final v = _restoring[key]! + dt / 0.32;
      if (v >= 1) {
        _restoring.remove(key);
      } else {
        _restoring[key] = v;
      }
    }
    for (final e in exits) {
      e.t += dt / e.duration;
    }
    if (exits.any((e) => e.done)) {
      exits.removeWhere((e) => e.done);
      finishedMove = true;
    }
    final b = blocked;
    if (b != null) {
      b.t += dt / BlockedAnim.duration;
      if (b.done) {
        blocked = null;
        finishedMove = true;
      }
    }
    if (hintId != null && _hintElapsed < hintPulseSeconds) {
      _hintElapsed += dt;
      hintPhase = (hintPhase + dt / 1.4) % 1;
    }
    notifyListeners();
    if (finishedMove) onMoveFinished?.call();
  }

  /// Completes all running move animations immediately (e.g. on dispose).
  void finishAll() {
    final hadMove = exits.isNotEmpty || blocked != null;
    exits.clear();
    blocked = null;
    _intro = 1;
    _restoring.clear();
    if (hadMove) onMoveFinished?.call();
  }

  double _introLocal(int index, int count) {
    if (_intro >= 1) return 1;
    final delay = count <= 1 ? 0.0 : index / count * 0.45;
    return ((_intro - delay) / 0.55).clamp(0.0, 1.0);
  }

  double entryScale(int id, int index, int count) {
    final r = _restoring[id];
    if (r != null) return Curves.easeOutBack.transform(r);
    final local = _introLocal(index, count);
    return local >= 1 ? 1 : Curves.easeOutBack.transform(local);
  }

  double entryOpacity(int id) {
    final r = _restoring[id];
    if (r != null) return r;
    return _intro >= 1 ? 1 : (_intro * 3).clamp(0.0, 1.0);
  }

  /// Restored (undone) arrows slide back in from their exit side.
  double entryOffset(int id) {
    final r = _restoring[id];
    if (r == null) return 0;
    return (1 - Curves.easeOutCubic.transform(r)) * 1.2;
  }
}
