import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double page = 20;
  static const double minTouchTarget = 48;
  static const double maxContentWidth = 480;
}

abstract final class AppRadius {
  static const double sm = 10;
  static const double input = 18;
  static const double button = 999;
  static const double tile = 22;
  static const double card = 28;
  static const double deck = 32;
  static const double pill = 999;
}

/// Shadows are reserved for elements that float or move.
abstract final class AppElevation {
  static const floating = [
    BoxShadow(color: Color(0x18174B3B), blurRadius: 26, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0D174B3B), blurRadius: 6, offset: Offset(0, 2)),
  ];
}

/// Keeps a large white title readable over any photo.
const photoScrim = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x000F2A21), Color(0xB30F2A21), Color(0xD90F2A21)],
  stops: [0, 0.45, 1],
);

/// Visual language for one discovery mode.
class ModeStyle {
  const ModeStyle({
    required this.surface,
    required this.tint,
    required this.ink,
    required this.solid,
    required this.onSolid,
    required this.like,
    required this.onLike,
  });

  final Color surface, tint, ink, solid, onSolid, like, onLike;

  static const calm = ModeStyle(
    surface: AppColors.primarySoft,
    tint: AppColors.primaryTint,
    ink: AppColors.primaryDark,
    solid: AppColors.primaryDark,
    onSolid: AppColors.surface,
    like: AppColors.primaryDark,
    onLike: AppColors.surface,
  );
  static const lively = ModeStyle(
    surface: AppColors.accentSoft,
    tint: AppColors.accentTint,
    ink: AppColors.accentInk,
    solid: AppColors.accent,
    onSolid: AppColors.onAccent,
    like: AppColors.accent,
    onLike: AppColors.onAccent,
  );
  static const warm = ModeStyle(
    surface: AppColors.sandSoft,
    tint: AppColors.sand,
    ink: AppColors.sandInk,
    solid: AppColors.sandInk,
    onSolid: AppColors.surface,
    like: AppColors.accent,
    onLike: AppColors.onAccent,
  );
}
