import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Status is always carried by an icon and text as well as color.
enum AppTone {
  neutral(
    AppColors.surfaceMuted,
    AppColors.textSecondaryStrong,
    Icons.circle_outlined,
  ),
  brand(AppColors.primarySoft, AppColors.primaryDark, Icons.check_rounded),
  accent(AppColors.accentSoft, AppColors.accentText, Icons.bolt_rounded),
  success(
    AppColors.primarySoft,
    AppColors.successText,
    Icons.check_circle_outline_rounded,
  ),
  warning(
    AppColors.warningSoft,
    AppColors.warningText,
    Icons.warning_amber_rounded,
  ),
  danger(
    AppColors.dangerSoft,
    AppColors.dangerText,
    Icons.error_outline_rounded,
  ),
  info(AppColors.infoSoft, AppColors.infoText, Icons.info_outline_rounded),
  warm(AppColors.sandSoft, AppColors.sandInk, Icons.circle_outlined),

  /// Reserved for professionally verified facts.
  verified(AppColors.primary, AppColors.surface, Icons.verified_rounded);

  const AppTone(this.background, this.foreground, this.icon);

  final Color background;
  final Color foreground;
  final IconData icon;
}

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.icon,
  });

  final String label;
  final AppTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: tone == AppTone.neutral
            ? Border.all(color: AppColors.border)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? tone.icon, size: 16, color: tone.foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: tone.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
  );
}

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.tone = AppTone.info,
    this.icon,
  });

  final String message;
  final AppTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon ?? tone.icon, size: 20, color: tone.foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(
                    color: tone.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon on a soft rounded tile, used to lead list rows.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tone = AppTone.brand});
  final IconData icon;
  final AppTone tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: tone.background,
      borderRadius: BorderRadius.circular(AppRadius.input),
    ),
    child: Icon(icon, size: 20, color: tone.foreground),
  );
}
