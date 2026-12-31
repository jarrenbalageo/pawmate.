import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData light = _build();

  static const _scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    secondaryContainer: AppColors.accentSoft,
    onSecondaryContainer: AppColors.accentText,
    error: AppColors.danger,
    onError: AppColors.surface,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.dangerText,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerHighest: AppColors.surfaceMuted,
    outline: AppColors.controlBorder,
    outlineVariant: AppColors.border,
    surfaceTint: Colors.transparent,
  );

  static const _text = TextTheme(
    displaySmall: AppTypography.display,
    headlineLarge: AppTypography.h1,
    headlineMedium: AppTypography.h1,
    headlineSmall: AppTypography.h2,
    titleLarge: AppTypography.h2,
    titleMedium: AppTypography.h3,
    bodyLarge: AppTypography.body,
    bodyMedium: AppTypography.bodySmall,
    bodySmall: AppTypography.caption,
    labelLarge: AppTypography.button,
    labelMedium: AppTypography.caption,
    labelSmall: AppTypography.caption,
  );

  static RoundedRectangleBorder _shape(double radius, [BorderSide? side]) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: side ?? BorderSide.none,
      );

  static OutlineInputBorder _input(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: color, width: width),
      );

  static ButtonStyle _button() => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppSpacing.minTouchTarget, 52),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 12),
    ),
    shape: WidgetStatePropertyAll(_shape(AppRadius.button)),
    textStyle: const WidgetStatePropertyAll(AppTypography.button),
    elevation: const WidgetStatePropertyAll(0),
    animationDuration: AppMotion.fast,
  );

  static ThemeData _build() => ThemeData(
    useMaterial3: true,
    colorScheme: _scheme,
    fontFamily: AppTypography.fontFamily,
    textTheme: _text,
    scaffoldBackgroundColor: AppColors.background,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTypography.h3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _button().copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.surfaceMuted
              : states.contains(WidgetState.pressed)
              ? AppColors.primaryDark
              : AppColors.primary,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.textSecondaryStrong
              : AppColors.surface,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button().copyWith(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? AppColors.textSecondaryStrong
              : AppColors.primaryDark,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? AppColors.surfaceMuted
              : s.contains(WidgetState.pressed)
              ? AppColors.primaryTint
              : AppColors.primarySoft,
        ),
        side: const WidgetStatePropertyAll(BorderSide.none),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.textPrimary),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(Icons.arrow_back_rounded),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primaryDark,
      contentTextStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.surface,
      ),
      actionTextColor: AppColors.primaryTint,
      shape: _shape(AppRadius.button),
      elevation: 0,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      elevation: 6,
      shadowColor: const Color(0x40174B3B),
      shape: _shape(
        AppRadius.tile,
        const BorderSide(color: AppColors.hairline),
      ),
      labelTextStyle: WidgetStatePropertyAll(AppTypography.label),
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: AppColors.accent,
      textColor: AppColors.onAccent,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.primaryDark,
      titleTextStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w500),
      subtitleTextStyle: AppTypography.mutedSmall,
    ),
    checkboxTheme: CheckboxThemeData(shape: _shape(6)),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.surface : null,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      textStyle: AppTypography.caption.copyWith(color: AppColors.surface),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.square(AppSpacing.minTouchTarget),
        textStyle: AppTypography.button,
        shape: _shape(AppRadius.button),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(AppSpacing.md),
      labelStyle: AppTypography.body.copyWith(color: AppColors.textSecondary),
      errorStyle: AppTypography.bodySmall.copyWith(color: AppColors.danger),
      errorMaxLines: 4,
      border: _input(AppColors.controlBorder),
      enabledBorder: _input(AppColors.controlBorder),
      focusedBorder: _input(AppColors.primary, 2),
      errorBorder: _input(AppColors.danger),
      focusedErrorBorder: _input(AppColors.danger, 2),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _shape(
        AppRadius.card,
        const BorderSide(color: AppColors.hairline),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryDark,
      checkmarkColor: AppColors.surface,
      side: WidgetStateBorderSide.resolveWith(
        (s) => BorderSide(
          color: s.contains(WidgetState.selected)
              ? AppColors.primaryDark
              : AppColors.controlBorder,
        ),
      ),
      labelStyle: AppTypography.label.copyWith(
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.surface
              : AppColors.textPrimary,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: _shape(AppRadius.card),
      titleTextStyle: AppTypography.h2,
      contentTextStyle: AppTypography.body,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalBackgroundColor: AppColors.surface,
      showDragHandle: true,
      dragHandleColor: AppColors.sand,
      dragHandleSize: Size(40, 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryDark,
      indicatorShape: const StadiumBorder(),
      height: 72,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.surface
              : AppColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppTypography.caption.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              )
            : AppTypography.caption.copyWith(color: AppColors.textSecondary),
      ),
    ),
  );
}
