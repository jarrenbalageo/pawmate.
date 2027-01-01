import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';

typedef _Sticker = ({
  String asset,
  double x,
  double y,
  double width,
  double height,
  double angle,
  Color? tape,
  bool hero,
});

/// Scrapbook-style pet sticker collage rendered behind authentication forms.
class AuthPetBackdrop extends StatelessWidget {
  const AuthPetBackdrop({
    super.key,
    required this.isRegister,
    required this.height,
  });

  final bool isRegister;
  final double height;

  static const _w = 390.0;
  static const _h = 244.0;

  static const _registerStickers = <_Sticker>[
    (
      asset: 'assets/images/welcome_1.jpg',
      x: 44,
      y: 158,
      width: 96,
      height: 106,
      angle: -0.15,
      tape: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_6.jpg',
      x: 112,
      y: 114,
      width: 84,
      height: 92,
      angle: 0.08,
      tape: null,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_3.jpg',
      x: 280,
      y: 112,
      width: 88,
      height: 96,
      angle: -0.09,
      tape: AppColors.accentTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_5.jpg',
      x: 348,
      y: 158,
      width: 94,
      height: 104,
      angle: 0.14,
      tape: null,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_center.jpg',
      x: 196,
      y: 136,
      width: 122,
      height: 136,
      angle: -0.03,
      tape: AppColors.accent,
      hero: true,
    ),
  ];

  static const _loginStickers = <_Sticker>[
    (
      asset: 'assets/images/welcome_4.jpg',
      x: 44,
      y: 158,
      width: 94,
      height: 104,
      angle: -0.14,
      tape: AppColors.accentTint,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_2.jpg',
      x: 114,
      y: 112,
      width: 84,
      height: 92,
      angle: 0.07,
      tape: null,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_1.jpg',
      x: 280,
      y: 114,
      width: 86,
      height: 94,
      angle: -0.08,
      tape: AppColors.sand,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_3.jpg',
      x: 348,
      y: 158,
      width: 96,
      height: 106,
      angle: 0.14,
      tape: null,
      hero: false,
    ),
    (
      asset: 'assets/images/welcome_7.jpg',
      x: 196,
      y: 136,
      width: 122,
      height: 136,
      angle: 0.03,
      tape: AppColors.accent,
      hero: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final stickers = isRegister ? _registerStickers : _loginStickers;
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
              const CustomPaint(painter: _BackdropPainter()),
              Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _w,
                    height: _h,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final s in stickers) _photoSticker(s),
                        _decalSticker(
                          left: 126,
                          top: 162,
                          angle: -0.18,
                          color: AppColors.accent,
                          icon: Icons.favorite_rounded,
                        ),
                        _decalSticker(
                          left: 244,
                          top: 156,
                          angle: 0.2,
                          color: AppColors.primary,
                          icon: Icons.pets_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Gentle edge vignette so the collage blends cleanly into the top bar and sheet.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x2E0F2A21),
                      Color(0x000F2A21),
                      Color(0x3D0F2A21),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoSticker(_Sticker s) {
    final pad = s.hero ? 6.0 : 5.0;
    final bottomPad = s.hero ? 14.0 : 11.0;
    const outerRadius = 14.0;
    const innerRadius = 9.0;

    return Positioned(
      left: s.x - s.width / 2,
      top: s.y - s.height / 2,
      width: s.width,
      height: s.height,
      child: Transform.rotate(
        angle: s.angle,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, bottomPad),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(outerRadius),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x400F2A21),
                    blurRadius: s.hero ? 18 : 12,
                    offset: Offset(0, s.hero ? 8 : 5),
                  ),
                  const BoxShadow(
                    color: Color(0x220F2A21),
                    blurRadius: 3,
                    offset: Offset(0, 1.5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(innerRadius),
                child: SizedBox.expand(
                  child: Image.asset(
                    s.asset,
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
            if (s.tape != null)
              Positioned(
                top: -6,
                child: Transform.rotate(
                  angle: s.hero ? 0.05 : -0.06,
                  child: Container(
                    width: s.hero ? 42 : 30,
                    height: 11,
                    decoration: BoxDecoration(
                      color: s.tape!.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _decalSticker({
    required double left,
    required double top,
    required double angle,
    required Color color,
    required IconData icon,
  }) => Positioned(
    left: left,
    top: top,
    child: Transform.rotate(
      angle: angle,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x330F2A21),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 15, color: AppColors.surface),
        ),
      ),
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.24),
      size.height * 0.48,
      Paint()..color = AppColors.accent.withValues(alpha: 0.13),
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.3),
      size.height * 0.44,
      Paint()..color = AppColors.sand.withValues(alpha: 0.12),
    );

    final pawPaint = Paint()..color = AppColors.background.withValues(alpha: 0.1);
    void paw(double fx, double fy, double r, double turn) {
      canvas
        ..save()
        ..translate(size.width * fx, size.height * fy)
        ..rotate(turn);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, r * 0.25),
          width: r * 1.1,
          height: r * 0.9,
        ),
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

    paw(0.24, 0.2, 12, -0.3);
    paw(0.76, 0.2, 12, 0.35);
    paw(0.52, 0.13, 10, -0.1);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => false;
}
