import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../matches/domain/pet_match.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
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
  late final AnimationController _anim =
      AnimationController.unbounded(vsync: this)..addListener(
        () => setState(() => _at = Offset.lerp(_from, _to, _anim.value)!),
      );
  Offset _at = Offset.zero, _from = Offset.zero, _to = Offset.zero;
  Size _size = const Size(1, 1);
  bool _leaving = false;
  bool _dragging = false;

  /// 1 when grabbed in the top half, -1 in the bottom half.
  double _grip = 1;

  double get _threshold => _size.width * 0.3;
  Candidate get _top => widget.candidates.first;

  void _reset() {
    _anim.stop();
    _at = Offset.zero;
    _leaving = false;
    _dragging = false;
  }

  @override
  void didUpdateWidget(SwipeDeck old) {
    super.didUpdateWidget(old);
    if (old.candidates.first.id != _top.id) _reset();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _begin(Offset target) {
    _anim.stop();
    _from = _at;
    _to = target;
    _anim.value = 0;
  }

  void _settle([double velocity = 0]) {
    final distance = _at.distance;
    if (context.reduceMotion || distance < 1) {
      _anim.stop();
      setState(() => _at = Offset.zero);
      return;
    }
    _begin(Offset.zero);
    _anim.animateWith(
      SpringSimulation(
        AppMotion.spring,
        0,
        1,
        (-velocity * _at.dx.sign / distance).clamp(-10, 10).toDouble(),
        snapToEnd: true,
      ),
    );
  }

  void _start(DragStartDetails d) {
    if (_leaving) return;
    _anim.stop();
    _dragging = true;
    _grip = d.localPosition.dy < _size.height * 0.6 ? 1 : -1;
  }

  void _drag(DragUpdateDetails d) {
    if (_leaving) return;
    final before = _at.dx.abs() >= _threshold;
    setState(() => _at += Offset(d.delta.dx, 0));
    if (!before && _at.dx.abs() >= _threshold) HapticFeedback.selectionClick();
  }

  // Drags only start horizontally, so scrolling inside the card stays safe.
  void _follow(PointerMoveEvent e) {
    if (_dragging && !_leaving && !context.reduceMotion) {
      setState(() => _at += Offset(0, e.delta.dy * 0.4));
    }
  }

  void _release(DragEndDetails d) {
    _dragging = false;
    if (_leaving) return;
    final v = d.primaryVelocity ?? 0;
    final dx = _at.dx;
    final flung = v.abs() > 900 && v.sign == dx.sign && dx.abs() > 40;
    if (dx.abs() >= _threshold || flung) {
      _commit(dx > 0 ? SwipeAction.like : SwipeAction.pass, v.abs() + 1);
    } else {
      _settle(v);
    }
  }

  Future<void> _commit(SwipeAction action, [double velocity = 0]) async {
    if (_leaving) return;
    final candidate = _top;
    HapticFeedback.lightImpact();
    if (!context.reduceMotion) {
      _leaving = true;
      final thrown = velocity > 0;
      if (!thrown) _grip = 1;
      final target = Offset(
        _size.width * 1.5 * (action == SwipeAction.like ? 1 : -1),
        _at.dy * 1.5,
      );
      final ms = thrown
          ? ((target.dx - _at.dx).abs() / velocity * 1000).clamp(140, 280)
          : AppMotion.standard.inMilliseconds;
      _begin(target);
      try {
        await _anim
            .animateTo(
              1,
              duration: Duration(milliseconds: ms.round()),
              curve: thrown ? Curves.easeOut : AppMotion.exit,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(_reset);
    }
    widget.onSwipe(candidate, action);
  }

  @override
  Widget build(BuildContext context) {
    final top = _top;
    final next = widget.candidates.elementAtOrNull(1);
    final progress = (_at.dx / _threshold).clamp(-1.0, 1.0);

    return Column(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _size = box.biggest;
              final reveal = (_at.dx.abs() / (_size.width * 0.8)).clamp(
                0.0,
                1.0,
              );
              final tilt = context.reduceMotion ? 0.0 : 0.055 * (1 - reveal);
              return Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  if (next != null)
                    ExcludeSemantics(
                      child: IgnorePointer(
                        child: Transform.translate(
                          offset: Offset(10 * (1 - reveal), 8 * (1 - reveal)),
                          child: Transform.rotate(
                            angle: tilt,
                            child: Transform.scale(
                              scale: 0.93 + 0.07 * reveal,
                              alignment: Alignment.bottomCenter,
                              child: Opacity(
                                opacity: 0.78 + 0.22 * reveal,
                                child: CandidateCard(
                                  key: ValueKey(next.id),
                                  candidate: next,
                                  mode: widget.mode,
                                  onTap: () {},
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Listener(
                    key: ValueKey(top.id),
                    onPointerMove: _follow,
                    child: GestureDetector(
                      onHorizontalDragStart: _start,
                      onHorizontalDragUpdate: _drag,
                      onHorizontalDragEnd: _release,
                      onHorizontalDragCancel: () {
                        _dragging = false;
                        if (!_leaving && _at != Offset.zero) _settle();
                      },
                      child: Transform.translate(
                        offset: _at,
                        child: Transform.rotate(
                          angle: context.reduceMotion
                              ? 0
                              : (_at.dx / _size.width) * 0.22 * _grip,
                          alignment: Alignment(0, _grip * 0.8),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CandidateCard(
                                candidate: top,
                                mode: widget.mode,
                                onTap: () => widget.onOpen(top),
                              ),
                              if (progress.abs() > 0.02)
                                _SwipeStamp(progress, widget.mode),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SwipeButtons(
          name: top.name,
          mode: widget.mode,
          progress: progress,
          onAction: _commit,
        ),
      ],
    );
  }
}

class _SwipeStamp extends StatelessWidget {
  const _SwipeStamp(this.progress, this.mode);
  final double progress;
  final PetMode mode;

  @override
  Widget build(BuildContext context) {
    final like = progress > 0;
    final t = progress.abs();
    final still = context.reduceMotion;
    final fg = like ? mode.style.onLike : AppColors.surface;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: like ? Alignment.topLeft : Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Opacity(
              opacity: t,
              child: Transform.rotate(
                angle: still ? 0 : (like ? -0.14 : 0.14),
                child: Transform.scale(
                  scale: still ? 1 : 0.8 + 0.2 * t,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: like ? mode.style.like : AppColors.textPrimary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(
                          like ? Icons.check_rounded : Icons.close_rounded,
                          color: fg,
                          size: 20,
                        ),
                        Text(
                          like ? 'Like' : 'Pass',
                          style: AppTypography.h3.copyWith(color: fg),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
