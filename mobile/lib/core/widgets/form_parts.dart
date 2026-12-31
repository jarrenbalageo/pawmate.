import 'package:flutter/widgets.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../accessibility/reduced_motion.dart';
import '../errors/failure.dart';
import 'app_status.dart';

extension FailureFields on Failure? {
  String? field(String name) => switch (this) {
    ValidationFailure(:final fieldErrors) => fieldErrors[name],
    _ => null,
  };

  /// First field message, for forms whose fields have no inline slot.
  String? get summary => switch (this) {
    ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty =>
      fieldErrors.values.first,
    final f => f?.message,
  };
}

class FailureBanner extends StatelessWidget {
  const FailureBanner(this.failure, {super.key});

  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final f = failure;
    if (f == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: AppBanner(
        message: f.summary!,
        tone: f is NetworkFailure ? AppTone.warning : AppTone.danger,
      ),
    );
  }
}

class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.title,
    required this.child,
    this.note,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: AppTypography.h3)),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            note!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.smd),
        child,
      ],
    ),
  );
}

class ChoiceWrap extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.choices,
    required this.selected,
    required this.onToggle,
    required this.labelOf,
  });

  final List<String> choices;
  final Set<String> selected;
  final void Function(String choice, bool selected) onToggle;
  final String Function(String choice) labelOf;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    children: [
      for (final c in choices)
        AppChoiceChip(
          label: labelOf(c),
          selected: selected.contains(c),
          onSelected: (on) => onToggle(c, on),
        ),
    ],
  );
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${(value * 100).round()}%',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 8,
        color: AppColors.primaryTint,
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedFractionallySizedBox(
          duration: context.motion(AppMotion.emphasized),
          curve: AppMotion.enter,
          widthFactor: value.clamp(0, 1),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        ),
      ),
    ),
  );
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${(value * 100).round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: context.motion(AppMotion.celebration),
      curve: AppMotion.enter,
      builder: (_, t, _) =>
          CustomPaint(size: const Size.square(28), painter: _Ring(t)),
    ),
  );
}

class _Ring extends CustomPainter {
  const _Ring(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primaryTint;
    canvas.drawOval(rect, paint);
    if (t > 0) {
      canvas.drawArc(
        rect,
        -1.5708,
        6.2832 * t,
        false,
        paint..color = AppColors.primary,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) => old.t != t;
}
