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
import '../../pets/domain/pet.dart';
import '../domain/pet_match.dart';

/// Resolves to true when the user wants to see their matches.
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
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: reduced ? AppMotion.fast : AppMotion.celebration,
              curve: AppMotion.enter,
              builder: (_, t, _) {
                final slide = reduced ? 0.0 : (1 - t) * 80;
                final pop = reduced
                    ? 1.0
                    : Curves.easeOutBack.transform(
                        ((t - 0.4) / 0.6).clamp(0.0, 1.0),
                      );
                return Opacity(
                  opacity: t,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: AppSpacing.sm,
                      children: [
                        Transform.translate(
                          offset: Offset(-slide, 0),
                          child: _Avatar(ownPhoto, match.petName),
                        ),
                        Transform.scale(
                          scale: pop,
                          child: const Icon(
                            Icons.pets_rounded,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(slide, 0),
                          child: _Avatar(
                            other.photos.firstOrNull?.thumbnailUrl,
                            other.name,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                'You and ${other.name}’s owner matched!',
                style: AppTypography.h2,
                textAlign: TextAlign.center,
              ),
            ),
            if (match.mode == PetMode.breeding)
              const AppBanner(
                message: 'A match is an introduction, not breeding clearance. Consult a veterinarian before any decision.',
              ),
            AppButton(
              label: 'View matches',
              onPressed: () => Navigator.of(context).pop(true),
            ),
            AppButton(
              label: 'Keep discovering',
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.path, this.name);
  final String? path;
  final String name;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: 96,
      child: PrivateImage(
        path: path,
        label: 'Photo of $name',
        fallback: Icons.pets_outlined,
      ),
    ),
  );
}
