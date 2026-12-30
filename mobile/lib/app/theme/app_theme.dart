import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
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
        foregroundColor: const WidgetStatePropertyAll(AppColors.primaryDark),
        backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.controlBorder),
        ),
      ),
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
      shape: _shape(AppRadius.card, const BorderSide(color: AppColors.border)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primarySoft,
      checkmarkColor: AppColors.primaryDark,
      side: const BorderSide(color: AppColors.controlBorder),
      labelStyle: AppTypography.bodySmall,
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
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primarySoft,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primaryDark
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
