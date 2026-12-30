import 'package:flutter/widgets.dart';

import '../../app/theme/app_motion.dart';
import '../accessibility/reduced_motion.dart';

/// One-shot entrance. Content stays interactive throughout.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.duration = AppMotion.emphasized,
    this.offset = 16,
  });

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final reduced = context.reduceMotion;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced ? AppMotion.fast : duration,
      curve: AppMotion.enter,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, reduced ? 0 : offset * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
