import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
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
    ),
    FitStatus.moreInfo => const AppStatusChip(
      label: 'More information needed',
      tone: AppTone.info,
    ),
    FitStatus.vetReview => const AppStatusChip(
      label: 'Veterinary review recommended',
      tone: AppTone.warning,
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
    final records = c.healthRecords.length;
    final tags = switch (mode) {
      PetMode.breeding => const <String>[],
      PetMode.playdate => [
        '${petLabel(c.activity)} activity',
        ...c.detailValues('availability').map(petLabel),
      ],
      PetMode.companion => c.temperament.map(petLabel).toList(),
    };
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: PrivateImage(
              path: c.photos.firstOrNull?.url,
              label: 'Photo of ${c.name}',
              fallback: Icons.pets_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Text(c.name, style: AppTypography.h2),
                Text(
                  '${c.summary}\n${c.place}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  c.bio,
                  style: AppTypography.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FitChip(c.fit),
                    if (mode == PetMode.breeding)
                      AppStatusChip(
                        label: switch (records) {
                          0 => 'No records shared',
                          1 => '1 record shared',
                          _ => '$records records shared',
                        },
                        icon: Icons.medical_information_outlined,
                      ),
                    for (final t in tags.take(3))
                      AppStatusChip(label: t, tone: mode.tone, icon: mode.icon),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
