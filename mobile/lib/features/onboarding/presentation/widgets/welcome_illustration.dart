import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/accessibility/reduced_motion.dart';

typedef _Bubble = ({
  String asset,
  double x,
  double y,
  double size,
  Color ring,
  double delay,
  bool hero,
});

/// Orbital collage of real pet portraits on the warm Pawmate canvas.
class WelcomeIllustration extends StatefulWidget {
  const WelcomeIllustration({super.key});

  @override
  State<WelcomeIllustration> createState() => _WelcomeIllustrationState();
}

class _WelcomeIllustrationState extends State<WelcomeIllustration>
    with SingleTickerProviderStateMixin {
  static const _satelliteShadow = [
    BoxShadow(color: Color(0x14174B3B), blurRadius: 12, offset: Offset(0, 4)),
  ];
  static const _w = 340.0;
  static const _h = 336.0;

  static const _bubbles = <_Bubble>[
    (
      asset: 'assets/images/welcome_center.jpg',
      x: 170,
      y: 168,
      size: 152,
      ring: AppColors.accent,
      delay: 0.0,
      hero: true,
    ),
    (
      asset: 'assets/images/welcome_1.jpg',
      x: 56,
      y: 58,
      size: 76,
      ring: AppColors.primary,
      delay: 0.1,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_2.jpg',
      x: 170,
      y: 34,
      size: 50,
      ring: AppColors.sand,
      delay: 0.15,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_3.jpg',
      x: 282,
      y: 56,
      size: 82,
      ring: AppColors.accent,
      delay: 0.2,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_4.jpg',
      x: 34,
      y: 176,
      size: 52,
      ring: AppColors.sand,
      delay: 0.25,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_5.jpg',
      x: 306,
      y: 166,
      size: 52,
      ring: AppColors.primary,
      delay: 0.3,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_6.jpg',
      x: 58,
      y: 274,
      size: 72,
      ring: AppColors.accent,
      delay: 0.34,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_8.jpg',
      x: 170,
      y: 298,
      size: 50,
      ring: AppColors.sand,
      delay: 0.38,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_7.jpg',
      x: 280,
      y: 272,
      size: 76,
      ring: AppColors.primary,
      delay: 0.42,
      hero: false,
    ),
  ];

  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.celebration,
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
    label: 'Collage of dogs and cats',
    child: Center(
      child: FittedBox(
        child: SizedBox(
          width: _w,
          height: _h,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _BackdropPainter()),
                ),
                for (final b in _bubbles) _portrait(b),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _portrait(_Bubble b) {
    final t = ((_controller.value - b.delay) / (1 - b.delay)).clamp(0.0, 1.0);
    final pop = AppMotion.pop.transform(t);
    final outer = b.hero ? 3.5 : 2.5;
    final inner = b.hero ? 3.5 : 2.0;

    return Positioned(
      left: b.x - b.size / 2,
      top: b.y - b.size / 2,
      width: b.size,
      height: b.size,
      child: Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.72 + 0.28 * pop,
          child: Container(
            padding: EdgeInsets.all(outer),
            decoration: BoxDecoration(
              color: b.ring,
              shape: BoxShape.circle,
              boxShadow: b.hero ? AppElevation.floating : _satelliteShadow,
            ),
            child: Container(
              padding: EdgeInsets.all(inner),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  b.asset,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.primarySoft,
                    child: Icon(
                      Icons.pets_rounded,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 340;
    final sy = size.height / 336;
    final ringPaint = Paint()
      ..color = AppColors.sand.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * sx;
    canvas.drawCircle(Offset(170 * sx, 168 * sy), 110 * sx, ringPaint);

    final pawPaint = Paint()..color = AppColors.sand.withValues(alpha: 0.5);
    void paw(double x, double y, double r, double turn) {
      canvas
        ..save()
        ..translate(x * sx, y * sy)
        ..rotate(turn);
      final s = r * sx;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, s * 0.25), width: s * 1.1, height: s * 0.9),
        pawPaint,
      );
      for (final (dx, dy) in [
        (-0.55, -0.35),
        (-0.18, -0.58),
        (0.18, -0.58),
        (0.55, -0.35),
      ]) {
        canvas.drawCircle(Offset(dx * s, dy * s), s * 0.22, pawPaint);
      }
      canvas.restore();
    }

    paw(112, 76, 12, -0.35);
    paw(230, 82, 11, 0.35);
    paw(262, 210, 13, 0.25);
    paw(82, 212, 11, -0.4);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => false;
}
