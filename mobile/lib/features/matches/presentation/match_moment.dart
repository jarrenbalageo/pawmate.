import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/pet_match.dart';

/// Resolves to true when the user wants to say hello.
Future<bool> showMatchMoment(
  BuildContext context,
  PetMatch match, {
  String? ownPhoto,
}) async {
  HapticFeedback.mediumImpact();
  final view = await showDialog<bool>(
    context: context,
    builder: (_) => _MatchMoment(match: match, ownPhoto: ownPhoto),
  );
  return view ?? false;
}

class _MatchMoment extends StatelessWidget {
  const _MatchMoment({required this.match, this.ownPhoto});
  final PetMatch match;
  final String? ownPhoto;

  @override
  Widget build(BuildContext context) {
    final other = match.candidate;
    final reduced = context.reduceMotion;
    final calm = match.mode == PetMode.breeding;
    final style = match.mode.style;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppSpacing.page),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: calm ? AppColors.primaryDark : style.tint,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: reduced ? AppMotion.fast : AppMotion.celebration,
                    curve: AppMotion.enter,
                    builder: (_, t, _) {
                      final m = reduced ? 1.0 : t;
                      final slide = (1 - m) * 120;
                      final tilt = calm ? 0.0 : 0.1 * m;
                      final join = reduced
                          ? 1.0
                          : AppMotion.pop.transform(
                              ((t - 0.3) / 0.7).clamp(0.0, 1.0),
                            );
                      Widget side(double dir, Widget child) =>
                          Transform.translate(
                            offset: Offset(dir * (slide + 58), 0),
                            child: Transform.rotate(
                              angle: dir * tilt,
                              child: child,
                            ),
                          );
                      return Opacity(
                        opacity: t,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 280,
                            height: 176,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                side(
                                  1,
                                  _Photo(
                                    other.photos.firstOrNull?.thumbnailUrl,
                                    other.name,
                                  ),
                                ),
                                side(-1, _Photo(ownPhoto, match.petName)),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: ExcludeSemantics(
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: AppColors.surface,
                                        shape: BoxShape.circle,
                                        boxShadow: AppElevation.floating,
                                      ),
                                      child: BrandMark(size: 38, join: join),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.smd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        'You and ${other.name}’s owner matched!',
                        style: AppTypography.h1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (calm)
                      const AppBanner(
                        message: 'A match is an introduction, not breeding clearance. Consult a veterinarian before any decision.',
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.xs,
                      children: [
                        AppButton(
                          label: 'Say hello',
                          icon: Icons.waving_hand_outlined,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                        AppButton(
                          label: 'Keep discovering',
                          variant: AppButtonVariant.text,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.path, this.name);
  final String? path;
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    width: 128,
    height: 148,
    padding: const EdgeInsets.all(AppSpacing.xs),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      boxShadow: AppElevation.floating,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: PrivateImage(
        path: path,
        label: 'Photo of $name',
        fallback: Icons.pets_outlined,
      ),
    ),
  );
}
