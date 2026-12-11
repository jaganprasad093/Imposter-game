import 'package:flutter/services.dart';

/// Semantic haptic feedback actions used across gameplay interactions.
enum HapticType { light, medium, heavy, selection }

/// Abstraction over platform haptics so ViewModels are easily testable.
abstract class HapticService {
  void setEnabled(bool enabled);
  Future<void> trigger(HapticType type);
}

/// Default Flutter [HapticFeedback] implementation.
class FlutterHapticService implements HapticService {
  bool _enabled = true;

  @override
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  @override
  Future<void> trigger(HapticType type) async {
    if (!_enabled) {
      return;
    }
    switch (type) {
      case HapticType.light:
        await HapticFeedback.lightImpact();
      case HapticType.medium:
        await HapticFeedback.mediumImpact();
      case HapticType.heavy:
        await HapticFeedback.heavyImpact();
      case HapticType.selection:
        await HapticFeedback.selectionClick();
    }
  }
}

/// Safe no-op [HapticService] for unit/widget tests.
class NoopHapticService implements HapticService {
  @override
  void setEnabled(bool enabled) {}

  @override
  Future<void> trigger(HapticType type) async {}
}
