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

/// Scales down while pressed without taking over the child's gestures.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true});
  final Widget child;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  Offset? _down;

  void _set(Offset? at) {
    if ((at == null) != (_down == null)) setState(() => _down = at);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled && !context.reduceMotion
        ? (e) => _set(e.position)
        : null,
    onPointerMove: (e) {
      if (_down case final d? when (e.position - d).distance > 12) _set(null);
    },
    onPointerUp: (_) => _set(null),
    onPointerCancel: (_) => _set(null),
    child: AnimatedScale(
      scale: _down == null ? 1 : AppMotion.pressedScale,
      duration: AppMotion.instant,
      curve: AppMotion.enter,
      child: widget.child,
    ),
  );
}
