import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/accessibility/reduced_motion.dart';

class WelcomeIllustration extends StatefulWidget {
  const WelcomeIllustration({super.key});

  @override
  State<WelcomeIllustration> createState() => _WelcomeIllustrationState();
}

class _WelcomeIllustrationState extends State<WelcomeIllustration>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.ambient * 3,
  );
  bool _played = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller
        ..stop()
        ..value = 1;
      _played = true;
    } else if (!_played) {
      _played = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Illustration of a dog and a cat sitting side by side',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: ColoredBox(
        color: AppColors.primaryDark,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _PetsPainter(_controller),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class _PetsPainter extends CustomPainter {
  _PetsPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const _ink = AppColors.textPrimary;
  static const _cream = Color(0xFFFFF6EC);
  static const _tan = Color(0xFFE2A56B);
  static const _brown = Color(0xFF8C5A3C);
  static const _grey = Color(0xFF7D8C93);
  static const _greyDark = Color(0xFF5E6C73);
  static const _leaf = AppColors.primary;

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _oval(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        _fill(color),
      );

  void _shape(Canvas c, List<Offset> points, Color color) {
    final path = Path()..addPolygon(points, true);
    c
      ..drawPath(path, _fill(color))
      ..drawPath(path, _stroke(color, 10));
  }

  void _face(Canvas c, double y, double spread) {
    for (final side in [-1.0, 1.0]) {
      c.drawCircle(Offset(side * spread, y), 5, _fill(_ink));
      c.drawCircle(Offset(side * spread + 1.6, y - 1.8), 1.6, _fill(_cream));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    const w = 340.0, h = 270.0;
    final scale = math.min(size.width / w * 1.08, size.height / h);
    final sway = math.sin(progress.value * math.pi * 6) * (1 - progress.value);
    final top =
        size.height - h * scale - math.max(0, size.height - h * scale) * 0.4;

    final enter = AppMotion.pop.transform((progress.value * 4).clamp(0, 1));
    canvas
      ..save()
      ..translate((size.width - w * scale) / 2, top - 10 * scale)
      ..scale(scale);

    void block(Rect r, Color color, double turn, [double tight = 999]) {
      const round = Radius.circular(999);
      canvas
        ..save()
        ..translate(r.center.dx, r.center.dy)
        ..rotate(turn)
        ..scale(enter)
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(
              center: Offset.zero,
              width: r.width,
              height: r.height,
            ),
            topLeft: round,
            topRight: round,
            bottomRight: round,
            bottomLeft: Radius.circular(tight),
          ),
          _fill(color),
        )
        ..restore();
    }

    block(const Rect.fromLTWH(36, -6, 196, 300), AppColors.primary, 0);
    block(const Rect.fromLTWH(160, 60, 154, 240), AppColors.accentTint, 0);
    block(const Rect.fromLTWH(256, -14, 64, 64), AppColors.accent, 0.25, 14);
    block(const Rect.fromLTWH(14, 4, 22, 30), AppColors.primaryTint, -0.4);
    block(const Rect.fromLTWH(40, -26, 18, 24), AppColors.primaryTint, -0.1);
    canvas.drawRRect(
      RRect.fromLTRBR(-400, 240, 740, 600, const Radius.circular(0)),
      _fill(AppColors.sand),
    );
    _sprig(canvas, const Offset(26, 250), -0.15);
    _sprig(canvas, const Offset(318, 250), 0.15);

    _oval(canvas, 170, 254, 250, 22, const Color(0xFFD9C8AE));
    _dog(canvas, sway);
    _cat(canvas, sway);
    canvas.restore();
  }

  void _sprig(Canvas c, Offset base, double angle) {
    c
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(angle)
      ..drawLine(Offset.zero, const Offset(0, -80), _stroke(_leaf, 5));
    for (var i = 0; i < 3; i++) {
      final y = -26.0 - i * 22;
      final side = i.isEven ? 1.0 : -1.0;
      c
        ..save()
        ..translate(side * 11, y)
        ..rotate(side * -0.5);
      _oval(c, 0, 0, 26, 13, _leaf);
      c.restore();
    }
    c.restore();
  }

  void _dog(Canvas c, double sway) {
    c
      ..save()
      ..translate(112, 0)
      ..drawPath(
        Path()
          ..moveTo(-40, 236)
          ..quadraticBezierTo(-82, 232, -80 + sway * 10, 196),
        _stroke(_brown, 16),
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          -50,
          150,
          50,
          254,
          topLeft: const Radius.circular(48),
          topRight: const Radius.circular(48),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
        _fill(_tan),
      );
    _oval(c, 0, 212, 48, 70, _cream);
    for (final x in [-22.0, 22.0]) {
      c.drawRRect(
        RRect.fromLTRBR(x - 13, 214, x + 13, 256, const Radius.circular(13)),
        _fill(_tan),
      );
      _oval(c, x, 250, 30, 16, _cream);
    }
    c.drawRRect(
      RRect.fromLTRBR(-40, 166, 40, 180, const Radius.circular(7)),
      _fill(AppColors.primary),
    );
    c.drawCircle(const Offset(0, 186), 7, _fill(AppColors.accent));

    c
      ..save()
      ..translate(0, 170)
      ..rotate(0.06 + sway * 0.05)
      ..translate(0, -50);
    _oval(c, 0, 0, 112, 100, _tan);
    _oval(c, 22, -10, 34, 36, _brown);
    for (final side in [-1.0, 1.0]) {
      c
        ..save()
        ..translate(side * 52, -6)
        ..rotate(side * -0.3);
      _oval(c, 0, 8, 32, 66, _brown);
      c.restore();
    }
    _face(c, -10, 21);
    _oval(c, 0, 20, 56, 40, _cream);
    _oval(c, 0, 34, 12, 14, AppColors.accent);
    c.drawPath(
      Path()
        ..moveTo(-11, 24)
        ..quadraticBezierTo(-5, 31, 0, 24)
        ..quadraticBezierTo(5, 31, 11, 24)
        ..moveTo(0, 24)
        ..lineTo(0, 16),
      _stroke(_ink, 3),
    );
    _oval(c, 0, 12, 20, 14, _ink);
    c
      ..restore()
      ..restore();
  }

  void _cat(Canvas c, double sway) {
    c
      ..save()
      ..translate(236, 0)
      ..drawPath(
        Path()
          ..moveTo(30, 244)
          ..cubicTo(78, 248, 70, 214, 62 - sway * 8, 196),
        _stroke(_greyDark, 14),
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          -38,
          176,
          38,
          254,
          topLeft: const Radius.circular(38),
          topRight: const Radius.circular(38),
          bottomLeft: const Radius.circular(16),
          bottomRight: const Radius.circular(16),
        ),
        _fill(_grey),
      );
    _oval(c, 0, 222, 34, 52, _cream);
    for (final x in [-16.0, 16.0]) {
      _oval(c, x, 251, 24, 14, _cream);
    }
    c.drawRRect(
      RRect.fromLTRBR(-30, 196, 30, 207, const Radius.circular(6)),
      _fill(AppColors.accent),
    );

    c
      ..save()
      ..translate(0, 198)
      ..rotate(-0.08 - sway * 0.05)
      ..translate(0, -36);
    for (final side in [-1.0, 1.0]) {
      _shape(c, [
        Offset(side * 40, -8),
        Offset(side * 36, -46),
        Offset(side * 8, -28),
      ], _grey);
      _shape(c, [
        Offset(side * 32, -20),
        Offset(side * 31, -34),
        Offset(side * 20, -26),
      ], AppColors.accent);
    }
    _oval(c, 0, 0, 96, 78, _grey);
    for (final x in [-10.0, 0.0, 10.0]) {
      c.drawLine(Offset(x, -34), Offset(x, -24), _stroke(_greyDark, 5));
    }
    _face(c, -4, 19);
    _oval(c, -8, 15, 22, 18, _cream);
    _oval(c, 8, 15, 22, 18, _cream);
    c.drawPath(
      Path()
        ..moveTo(-5, 7)
        ..lineTo(5, 7)
        ..lineTo(0, 13)
        ..close(),
      _fill(AppColors.accentText),
    );
    for (final side in [-1.0, 1.0]) {
      c
        ..drawLine(
          Offset(side * 26, 10),
          Offset(side * 52, 6),
          _stroke(_greyDark, 2.5),
        )
        ..drawLine(
          Offset(side * 26, 17),
          Offset(side * 52, 20),
          _stroke(_greyDark, 2.5),
        );
    }
    c
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_PetsPainter old) => old.progress != progress;
}
