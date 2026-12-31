import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const primary = Color(0xFF246B55);
  static const primaryDark = Color(0xFF174B3B);
  static const primarySoft = Color(0xFFE7F2ED);
  static const accent = Color(0xFFF28B68);
  static const accentSoft = Color(0xFFFFF0E9);
  static const background = Color(0xFFF4EFE6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEAE3D7);
  static const surfaceDeep = Color(0xFF284F43);
  static const textPrimary = Color(0xFF252B28);
  static const textSecondary = Color(0xFF5D6862);
  static const border = Color(0xFFE2DDD3);
  static const success = Color(0xFF287A55);
  static const warning = Color(0xFFA86A18);
  static const danger = Color(0xFFB94343);
  static const info = Color(0xFF376D9A);

  // Derived tones: keep text at 4.5:1 and control outlines at 3:1.
  static const onAccent = textPrimary;
  static const textSecondaryStrong = Color(0xFF4F5A54);
  static const controlBorder = Color(0xFF7B857F);
  static const accentText = Color(0xFF9A4A2E);
  static const successText = Color(0xFF226B4A);
  static const warningText = Color(0xFF8A5710);
  static const warningSoft = Color(0xFFF8EEDD);
  static const dangerText = Color(0xFFA33A3A);
  static const dangerSoft = Color(0xFFF8E8E6);
  static const infoText = Color(0xFF2F6290);
  static const infoSoft = Color(0xFFE6EEF5);

  // Tonal surfaces. Use textPrimary or the paired ink on the stronger tints.
  static const primaryTint = Color(0xFFCDE5D9);
  static const accentTint = Color(0xFFFBD9CB);
  static const accentInk = Color(0xFF8A3F25);
  static const sandSoft = Color(0xFFEDE2D1);
  static const sand = Color(0xFFE4D3BA);
  static const sandInk = Color(0xFF6B4F32);
  static const hairline = Color(0xFFECE8E0);
  static const scrim = Color(0xFF0F2A21);
}
