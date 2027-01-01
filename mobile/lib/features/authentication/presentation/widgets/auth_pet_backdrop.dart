import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

typedef _Frame = ({
  String asset,
  double x,
  double y,
  double width,
  double height,
  double angle,
  double radius,
  Color ring,
  bool hero,
});

/// Editorial pet portrait collage rendered behind authentication forms.
class AuthPetBackdrop extends StatelessWidget {
  const AuthPetBackdrop({
    super.key,
    required this.isRegister,
    required this.height,
  });

  final bool isRegister;
  final double height;

  static const _w = 390.0;
  static const _h = 240.0;

  static const _registerFrames = <_Frame>[
    (
      asset: 'assets/images/welcome_1.jpg',
      x: 42,
      y: 148,
      width: 94,
      height: 114,
      angle: -0.1,
      radius: 47,
      ring: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_6.jpg',
      x: 114,
      y: 108,
      width: 82,
      height: 98,
      angle: -0.05,
      radius: 41,
      ring: AppColors.accentTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_3.jpg',
      x: 280,
      y: 106,
      width: 86,
      height: 104,
      angle: 0.06,
      radius: 43,
      ring: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_5.jpg',
      x: 348,
      y: 150,
      width: 92,
      height: 112,
      angle: 0.1,
      radius: 46,
      ring: AppColors.primaryTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_center.jpg',
      x: 195,
      y: 132,
      width: 124,
      height: 146,
      angle: 0.0,
      radius: 62,
      ring: AppColors.accent,
      hero: true,
    ),
  ];

  static const _loginFrames = <_Frame>[
    (
      asset: 'assets/images/welcome_4.jpg',
      x: 44,
      y: 148,
      width: 94,
      height: 114,
      angle: -0.1,
      radius: 47,
      ring: AppColors.accentTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_2.jpg',
      x: 116,
      y: 106,
      width: 80,
      height: 96,
      angle: -0.05,
      radius: 40,
      ring: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_8.jpg',
      x: 278,
      y: 108,
      width: 82,
      height: 98,
      angle: 0.05,
      radius: 41,
      ring: AppColors.primaryTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_3.jpg',
      x: 348,
      y: 148,
      width: 94,
      height: 114,
      angle: 0.1,
      radius: 47,
      ring: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_7.jpg',
      x: 195,
      y: 132,
      width: 124,
      height: 146,
      angle: 0.0,
      radius: 62,
      ring: AppColors.accent,
      hero: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final frames = isRegister ? _registerFrames : _loginFrames;
    return ExcludeSemantics(
      child: ClipRect(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                      Color(0xFF1B5543),
                    ],
                  ),
                ),
              ),
              const CustomPaint(painter: _ArtisticPainter()),
              Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _w,
                    height: _h,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [for (final f in frames) _frame(f)],
                    ),
                  ),
                ),
              ),
              // Soft bottom veil so portraits melt cleanly under the cream sheet.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x33174B3B),
                      Color(0x00174B3B),
                      Color(0x55174B3B),
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frame(_Frame f) {
    final border = f.hero ? 3.5 : 2.5;
    return Positioned(
      left: f.x - f.width / 2,
      top: f.y - f.height / 2,
      width: f.width,
      height: f.height,
      child: Transform.rotate(
        angle: f.angle,
        child: Container(
          padding: EdgeInsets.all(border),
          decoration: BoxDecoration(
            color: f.ring,
            borderRadius: BorderRadius.circular(f.radius),
            boxShadow: f.hero
                ? AppElevation.floating
                : const [
                    BoxShadow(
                      color: Color(0x330F2A21),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
          ),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(f.radius - border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(f.radius - border - 2),
              child: Image.asset(
                f.asset,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.primarySoft,
                  child: Icon(Icons.pets_rounded, color: AppColors.primaryDark),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtisticPainter extends CustomPainter {
  const _ArtisticPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Organic botanical blobs behind the gallery frames.
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.24),
      size.height * 0.48,
      Paint()..color = AppColors.accent.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.3),
      size.height * 0.44,
      Paint()..color = AppColors.sand.withValues(alpha: 0.13),
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.65),
      size.height * 0.56,
      Paint()
        ..color = AppColors.background.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final pawPaint = Paint()..color = AppColors.background.withValues(alpha: 0.1);
    void paw(double fx, double fy, double r, double turn) {
      canvas
        ..save()
        ..translate(size.width * fx, size.height * fy)
        ..rotate(turn);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, r * 0.25), width: r * 1.1, height: r * 0.9),
        pawPaint,
      );
      for (final (dx, dy) in [
        (-0.55, -0.35),
        (-0.18, -0.58),
        (0.18, -0.58),
        (0.55, -0.35),
      ]) {
        canvas.drawCircle(Offset(dx * r, dy * r), r * 0.22, pawPaint);
      }
      canvas.restore();
    }

    paw(0.24, 0.22, 13, -0.3);
    paw(0.76, 0.2, 12, 0.35);
    paw(0.52, 0.14, 10, -0.1);
  }

  @override
  bool shouldRepaint(_ArtisticPainter old) => false;
}
