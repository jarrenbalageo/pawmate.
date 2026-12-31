import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../accessibility/reduced_motion.dart';
import 'fade_slide_in.dart';

enum AppButtonVariant { primary, secondary, text }

/// Circular badge that sits inside pill primary CTAs and stat cards.
class PillIconBadge extends StatelessWidget {
  const PillIconBadge(
    this.icon, {
    super.key,
    this.background = AppColors.surface,
    this.foreground = AppColors.primaryDark,
    this.size = 32,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
    child: Icon(icon, size: size * 0.56, color: foreground),
  );
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final text = Text(label, textAlign: TextAlign.center);
    final useBadge =
        icon != null &&
        variant == AppButtonVariant.primary &&
        action != null &&
        !context.largeText;
    final child = isLoading
        ? Semantics(
            label: '$label, in progress',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: text),
              ],
            ),
          )
        : icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: useBadge ? AppSpacing.smd : AppSpacing.sm,
            children: [
              useBadge ? PillIconBadge(icon!) : Icon(icon, size: 20),
              Flexible(child: text),
            ],
          );

    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        style: useBadge
            ? FilledButton.styleFrom(
                padding: const EdgeInsets.fromLTRB(10, 8, AppSpacing.lg, 8),
              )
            : null,
        onPressed: action,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: action,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: action, child: child),
    };
    return Pressable(
      enabled: action != null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
