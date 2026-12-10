import 'package:flutter/services.dart';

/// Haptic feedback via Flutter's built-in HapticFeedback (no permission
/// needed: it uses the view's haptic feedback, not the vibrator service).
class HapticsService {
  bool enabled = true;

  void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }

  void selection() {
    if (enabled) HapticFeedback.selectionClick();
  }
}
