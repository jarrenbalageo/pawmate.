import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../accessibility/reduced_motion.dart';
import 'app_button.dart';
import 'fade_slide_in.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final card = Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: color == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    return onTap == null ? card : Pressable(child: card);
  }
}

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  sheetAnimationStyle: context.reduceMotion
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: AppMotion.emphasized,
          reverseDuration: AppMotion.standard,
        ),
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: AppTypography.h2)),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    ),
  ),
);

Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      scrollable: true,
      actions: [
        AppButton(
          label: cancelLabel,
          variant: AppButtonVariant.text,
          expand: false,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Large title for the top-level tabs.
class TabHeader extends StatelessWidget implements PreferredSizeWidget {
  const TabHeader(this.title, {super.key, this.leading, this.actions});
  final String title;

  /// Replaces the visible title; [title] stays available to screen readers.
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    titleSpacing: AppSpacing.page,
    actionsPadding: const EdgeInsets.only(right: AppSpacing.smd),
    titleTextStyle: AppTypography.h1,
    title: leading == null
        ? Text(title)
        : Semantics(header: true, label: title, child: leading),
    actions: actions,
  );
}

/// One-of-many pill selector matching the floating pill chip language.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.color = AppColors.primaryDark,
    this.onColor = AppColors.surface,
  });

  final List<T> options;
  final T value;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final Color color, onColor;

  Widget _pill(BuildContext context, T o) {
    final on = o == value;
    final radius = BorderRadius.circular(AppRadius.pill);
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: context.motion(AppMotion.fast),
        decoration: BoxDecoration(
          color: on ? color : AppColors.surface,
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: () => onChanged(o),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
                minWidth: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Center(
                  widthFactor: 1,
                  child: AnimatedDefaultTextStyle(
                    duration: context.motion(AppMotion.fast),
                    style: AppTypography.label.copyWith(
                      color: on ? onColor : AppColors.textPrimary,
                    ),
                    child: Text(labelOf(o), maxLines: 1),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: AppSpacing.sm,
      children: [for (final o in options) _pill(context, o)],
    ),
  );
}
