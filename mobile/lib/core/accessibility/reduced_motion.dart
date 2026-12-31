import 'package:flutter/widgets.dart';

extension ReducedMotion on BuildContext {
  bool get largeText =>
      (MediaQuery.maybeTextScalerOf(this)?.scale(1) ?? 1) >= 1.5;

  /// Android reports `disableAnimations`; iOS reports `reduceMotion`.
  bool get reduceMotion =>
      (MediaQuery.maybeDisableAnimationsOf(this) ?? false) ||
      (MediaQuery.maybeReduceMotionOf(this) ?? false);

  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
