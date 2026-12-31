import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/widgets/app_status.dart';
import '../../matches/domain/pet_match.dart';
import '../../pets/domain/pet.dart';
import '../domain/discovery.dart';
import 'candidate_widgets.dart';

/// One draggable card over the next, with buttons for the same actions.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.candidates,
    required this.mode,
    required this.onSwipe,
    required this.onOpen,
  });

  final List<Candidate> candidates;
  final PetMode mode;
  final void Function(Candidate candidate, SwipeAction action) onSwipe;
  final ValueChanged<Candidate> onOpen;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this)
    ..addListener(() => setState(() => _dx = _tween.evaluate(_anim)));
  Animatable<double> _tween = Tween(begin: 0, end: 0);
  double _dx = 0;
  double _width = 1;
  bool _leaving = false;

  double get _threshold => _width * 0.3;
  Candidate get _top => widget.candidates.first;

  @override
  void didUpdateWidget(SwipeDeck old) {
    super.didUpdateWidget(old);
    if (old.candidates.first.id != _top.id) {
      _anim.stop();
      _dx = 0;
      _leaving = false;
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  TickerFuture _animateTo(double target, Curve curve) {
    _tween = Tween(begin: _dx, end: target).chain(CurveTween(curve: curve));
    _anim.duration = AppMotion.standard;
    return _anim.forward(from: 0);
  }

  void _drag(DragUpdateDetails d) {
    if (_leaving) return;
    _anim.stop();
    final before = _dx.abs() >= _threshold;
    setState(() => _dx += d.delta.dx);
    if (!before && _dx.abs() >= _threshold) HapticFeedback.selectionClick();
  }

  void _release(DragEndDetails d) {
    if (_leaving) return;
    final v = d.primaryVelocity ?? 0;
    final flung = v.abs() > 900 && v.sign == _dx.sign && _dx.abs() > 40;
    if (_dx.abs() >= _threshold || flung) {
      _commit(_dx > 0 ? SwipeAction.like : SwipeAction.pass);
    } else {
      _animateTo(0, AppMotion.enter);
    }
  }

  Future<void> _commit(SwipeAction action) async {
    if (_leaving) return;
    final candidate = _top;
    HapticFeedback.lightImpact();
    if (!context.reduceMotion) {
      _leaving = true;
      final target = _width * 1.4 * (action == SwipeAction.like ? 1 : -1);
      try {
        await _animateTo(target, AppMotion.exit).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() {
        _dx = 0;
        _leaving = false;
      });
    }
    widget.onSwipe(candidate, action);
  }

  @override
  Widget build(BuildContext context) {
    final top = _top;
    final next = widget.candidates.elementAtOrNull(1);
    final progress = (_dx / _threshold).clamp(-1.0, 1.0);

    return Column(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _width = box.maxWidth;
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (next != null)
                    ExcludeSemantics(
                      child: IgnorePointer(
                        child: Transform.scale(
                          scale: 0.95 + 0.05 * progress.abs(),
                          child: CandidateCard(
                            key: ValueKey(next.id),
                            candidate: next,
                            mode: widget.mode,
                            onTap: () {},
                          ),
                        ),
                      ),
                    ),
                  GestureDetector(
                    key: ValueKey(top.id),
                    onHorizontalDragUpdate: _drag,
                    onHorizontalDragEnd: _release,
                    onHorizontalDragCancel: () {
                      if (!_leaving && _dx != 0) {
                        _animateTo(0, AppMotion.enter);
                      }
                    },
                    child: Transform.translate(
                      offset: Offset(_dx, 0),
                      child: Transform.rotate(
                        angle: context.reduceMotion ? 0 : progress * 0.08,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CandidateCard(
                              candidate: top,
                              mode: widget.mode,
                              onTap: () => widget.onOpen(top),
                            ),
                            if (progress != 0)
                              Align(
                                alignment: progress > 0
                                    ? Alignment.topLeft
                                    : Alignment.topRight,
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Opacity(
                                    opacity: progress.abs(),
                                    child: ExcludeSemantics(
                                      child: progress > 0
                                          ? const AppStatusChip(
                                              label: 'Like',
                                              tone: AppTone.success,
                                            )
                                          : const AppStatusChip(
                                              label: 'Pass',
                                              tone: AppTone.danger,
                                              icon: Icons.close_rounded,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SwipeButtons(name: top.name, onAction: _commit),
      ],
    );
  }
}
