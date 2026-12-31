import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../matches/domain/pet_match.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/discovery.dart';

extension CandidateText on Candidate {
  String get summary => [
    breed,
    ageLabel(ageMonths, ageConfidence) ?? 'Age unknown',
    sex == 'unknown' ? 'Sex unknown' : petLabel(sex),
  ].join(' · ');

  String get place => distanceKm == null ? city : 'About $distanceKm km away';

  List<String> detailValues(String key) => switch (details[key]) {
    final List<dynamic> list => list.cast<String>(),
    final String s when s != 'unknown' => [s],
    _ => const [],
  };
}

/// Owner-facing labels read oddly when describing someone else's pet.
String candidateLabel(String key) => switch (key) {
  'owner_records' => 'Owner’s own records',
  _ => petLabel(key),
};

class FitChip extends StatelessWidget {
  const FitChip(this.fit, {super.key});
  final FitStatus fit;

  @override
  Widget build(BuildContext context) => switch (fit) {
    FitStatus.profileFit => const AppStatusChip(
      label: 'Profile fit',
      tone: AppTone.brand,
      icon: Icons.join_inner_rounded,
    ),
    FitStatus.moreInfo => const AppStatusChip(
      label: 'More information needed',
      tone: AppTone.info,
      icon: Icons.help_outline_rounded,
    ),
    FitStatus.vetReview => const AppStatusChip(
      label: 'Veterinary review recommended',
      tone: AppTone.warning,
      icon: Icons.medical_services_outlined,
    ),
  };
}

class CandidateCard extends StatelessWidget {
  const CandidateCard({
    super.key,
    required this.candidate,
    required this.mode,
    required this.onTap,
  });

  final Candidate candidate;
  final PetMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = candidate;
    final style = mode.style;
    final calm = mode == PetMode.breeding;
    final records = c.healthRecords.length;
    final verified = c.healthRecords.where((r) => r.isVerified).length;
    final tags = switch (mode) {
      PetMode.breeding => const <String>[],
      PetMode.playdate => [
        '${petLabel(c.activity)} activity',
        ...c.detailValues('availability').map(petLabel),
      ],
      PetMode.companion => c.temperament.map(petLabel).toList(),
    };
    final radius = BorderRadius.circular(AppRadius.deck);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppElevation.floating,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, box) {
            // Only the large name sits on the photo, and only when it fits.
            final overlay = !context.largeText && box.maxHeight >= 300;
            final name = Row(
              children: [
                Expanded(
                  child: Text(
                    c.name,
                    maxLines: overlay ? 1 : null,
                    overflow: overlay ? TextOverflow.ellipsis : null,
                    style: overlay
                        ? AppTypography.display.copyWith(
                            color: AppColors.surface,
                          )
                        : AppTypography.h2,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: overlay ? AppColors.surface : style.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: AppColors.primaryDark,
                    semanticLabel: 'View details',
                  ),
                ),
              ],
            );
            final photo = Stack(
              fit: StackFit.expand,
              children: [
                PrivateImage(
                  path: c.photos.firstOrNull?.url,
                  label: 'Photo of ${c.name}',
                  fallback: Icons.pets_outlined,
                ),
                if (overlay)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: const BoxDecoration(gradient: photoScrim),
                      padding: const EdgeInsets.fromLTRB(20, 48, 16, 16),
                      child: name,
                    ),
                  ),
              ],
            );
            return InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: photo,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: box.maxHeight * (overlay ? 0.5 : 0.75),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.smd,
                        children: [
                          if (!overlay) name,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(c.summary, style: AppTypography.label),
                              Row(
                                spacing: AppSpacing.xs,
                                children: [
                                  Icon(
                                    Icons.place_outlined,
                                    size: 16,
                                    color: style.ink,
                                  ),
                                  Flexible(
                                    child: Text(
                                      c.place,
                                      style: AppTypography.mutedSmall.copyWith(
                                        color: style.ink,
                                        fontWeight: mode == PetMode.playdate
                                            ? FontWeight.w600
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (calm && overlay && c.bio.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    c.bio,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.mutedSmall,
                                  ),
                                ),
                            ],
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              FitChip(c.fit),
                              if (calm)
                                AppStatusChip(
                                  label: switch (records) {
                                    0 => 'No records shared',
                                    1 => '1 record shared',
                                    _ => '$records records shared',
                                  },
                                  icon: Icons.medical_information_outlined,
                                ),
                              if (calm && verified > 0)
                                AppStatusChip(
                                  label: '$verified verified',
                                  tone: AppTone.verified,
                                ),
                              for (final t in tags.take(2)) _ModeTag(t, mode),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModeTag extends StatelessWidget {
  const _ModeTag(this.label, this.mode);
  final String label;
  final PetMode mode;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: mode.style.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(mode.icon, size: 16, color: mode.style.ink),
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: mode.style.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class SwipeButtons extends StatelessWidget {
  const SwipeButtons({
    super.key,
    required this.name,
    required this.onAction,
    this.mode = PetMode.breeding,
    this.progress = 0,
  });
  final String name;
  final ValueChanged<SwipeAction> onAction;
  final PetMode mode;

  /// Drag progress from -1 (pass) to 1 (like).
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pass = (-progress).clamp(0.0, 1.0);
    final like = progress.clamp(0.0, 1.0);
    final compact = context.largeText;

    Widget button(
      SwipeAction action,
      String label,
      IconData icon,
      Color bg,
      Color fg,
      double active,
      int flex, {
      Color? badgeFg,
    }) => Expanded(
      flex: flex,
      child: Transform.scale(
        scale: context.reduceMotion ? 1 : 1 + active * 0.05,
        child: Pressable(
          child: Semantics(
            label: action == SwipeAction.like ? 'Like $name' : 'Pass on $name',
            button: true,
            excludeSemantics: true,
            onTap: () => onAction(action),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                minimumSize: const Size(0, 56),
                padding: EdgeInsets.symmetric(
                  horizontal: badgeFg != null && !compact ? 10 : AppSpacing.sm,
                ),
              ),
              onPressed: () => onAction(action),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  if (badgeFg != null && !compact)
                    PillIconBadge(
                      icon,
                      background: AppColors.surface,
                      foreground: badgeFg,
                      size: 36,
                    )
                  else
                    Icon(icon, size: 20),
                  Flexible(child: Text(label, maxLines: 1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final passing = pass > 0.5;
    final likeIcon = mode == PetMode.breeding
        ? Icons.check_rounded
        : Icons.pets_rounded;
    return Row(
      spacing: AppSpacing.smd,
      children: [
        button(
          SwipeAction.pass,
          'Pass',
          Icons.close_rounded,
          passing ? AppColors.textPrimary : AppColors.surface,
          passing ? AppColors.surface : AppColors.textPrimary,
          pass,
          2,
        ),
        button(
          SwipeAction.like,
          'Like',
          likeIcon,
          AppColors.primaryDark,
          AppColors.surface,
          like,
          3,
          badgeFg: mode == PetMode.breeding
              ? AppColors.primaryDark
              : AppColors.accentInk,
        ),
      ],
    );
  }
}
