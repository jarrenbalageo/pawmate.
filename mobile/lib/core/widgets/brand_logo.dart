import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../config/app_config.dart';

/// A paw whose pad is two interlocking halves, one per owner.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 36,
    this.monochrome,
    this.main = AppColors.primary,
    this.join = 1,
  });

  final double size;
  final Color? monochrome;
  final Color main;

  /// 0 keeps the halves apart; 1 locks them together.
  final double join;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BrandMarkPainter(monochrome, main, join),
  );
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const ExcludeSemantics(child: BrandMark()),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: Text(
          AppBrand.name,
          style: AppTypography.h2.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.9,
          ),
        ),
      ),
    ],
  );
}

/// App icon variant: the mark on a rounded green square.
class BrandIcon extends StatelessWidget {
  const BrandIcon({super.key, this.size = 96, this.rounded = true});
  final double size;
  final bool rounded;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: rounded ? BorderRadius.circular(size * 0.24) : null,
    ),
    child: BrandMark(size: size * 0.64, main: AppColors.background),
  );
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter(this.monochrome, this.main, this.join);

  final Color? monochrome;
  final Color main;
  final double join;

  // Two leaning lobes share one pad. The gap keeps them distinct in one color.
  static Path _lobe(double x, double turn, [double grow = 0]) =>
      (Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: 19 + grow * 2,
                height: 25 + grow * 2,
              ),
              const Radius.circular(12),
            ),
          ))
          .transform(
            (Matrix4.translationValues(x, 33.5, 0)..rotateZ(turn)).storage,
          );

  static final _left = _lobe(17.5, 0.42);
  static final _right = Path.combine(
    PathOperation.difference,
    _lobe(30.5, -0.42),
    _lobe(17.5, 0.42, 2.4),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final a = Paint()..color = monochrome ?? main;
    final b = Paint()..color = monochrome ?? AppColors.accent;
    final apart = (1 - join) * 14;

    canvas
      ..drawPath(_left.shift(Offset(-apart, 0)), a)
      ..drawPath(_right.shift(Offset(apart, 0)), b);

    final grow = ((join - 0.5) * 2).clamp(0.0, 1.2);
    if (grow == 0) return;
    for (final (x, y, w, h, turn, paint) in [
      (7.5, 19.0, 8.5, 11.0, -0.5, a),
      (18.0, 10.5, 9.5, 12.5, -0.18, a),
      (30.0, 10.5, 9.5, 12.5, 0.18, b),
      (40.5, 19.0, 8.5, 11.0, 0.5, b),
    ]) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(turn)
        ..scale(grow)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) =>
      old.monochrome != monochrome || old.main != main || old.join != join;
}

/// Soft cluster of the brand's rounded shapes around one icon.
class BrandSpot extends StatelessWidget {
  const BrandSpot(this.icon, {super.key, this.quiet = false});
  final IconData icon;

  /// Calmer palette for errors and offline states.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    Widget blob(
      double l,
      double t,
      double w,
      double h,
      Color c,
      double turn, [
      BorderRadius? r,
    ]) => Positioned(
      left: l,
      top: t,
      child: Transform.rotate(
        angle: turn * math.pi,
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: r ?? BorderRadius.circular(AppRadius.pill),
          ),
        ),
      ),
    );
    const leaf = BorderRadius.only(
      topLeft: Radius.circular(40),
      topRight: Radius.circular(40),
      bottomRight: Radius.circular(40),
      bottomLeft: Radius.circular(12),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 168,
        height: 128,
        child: Stack(
          alignment: Alignment.center,
          children: [
            blob(8, 44, 72, 72, AppColors.sand, 0),
            blob(
              104,
              8,
              52,
              52,
              quiet ? AppColors.primaryTint : AppColors.accent,
              0.08,
              leaf,
            ),
            blob(
              124,
              92,
              28,
              20,
              quiet ? AppColors.controlBorder : AppColors.primary,
              -0.2,
            ),
            blob(22, 14, 14, 18, AppColors.primaryTint, -0.15),
            blob(40, 20, 88, 88, AppColors.primaryTint, -0.04, leaf),
            Icon(icon, size: 40, color: AppColors.primaryDark),
          ],
        ),
      ),
    );
  }
}
