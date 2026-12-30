import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../config/app_config.dart';

// TODO(brand): replace this interim mark with the final logo.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.monochrome});

  final double size;
  final Color? monochrome;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BrandMarkPainter(monochrome),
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
          ),
        ),
      ),
    ],
  );
}

/// A paw whose pad is formed by two overlapping shapes.
class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter(this.monochrome);

  final Color? monochrome;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final main = Paint()..color = monochrome ?? AppColors.primary;
    final pair = Paint()..color = monochrome ?? AppColors.accent;

    for (final (x, y, r) in const [
      (8.0, 20.0, 4.6),
      (17.5, 10.5, 5.2),
      (30.5, 10.5, 5.2),
      (40.0, 20.0, 4.6),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 1.8, height: r * 2.2),
        main,
      );
    }

    final left = Path()
      ..addOval(Rect.fromCircle(center: const Offset(19, 33), radius: 10));
    final right = Path()
      ..addOval(Rect.fromCircle(center: const Offset(29, 33), radius: 10));
    canvas
      ..drawPath(left, main)
      ..drawPath(right, pair)
      ..drawPath(
        Path.combine(PathOperation.intersect, left, right),
        Paint()..color = monochrome ?? AppColors.primaryDark,
      );
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) => old.monochrome != monochrome;
}
