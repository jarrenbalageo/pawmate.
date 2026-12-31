import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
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
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PrivateImage(
                path: c.photos.firstOrNull?.url,
                label: 'Photo of ${c.name}',
                fallback: Icons.pets_outlined,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.65),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.name, style: AppTypography.h2)),
                        const Icon(
                          Icons.info_outline_rounded,
                          semanticLabel: 'View details',
                        ),
                      ],
                    ),
                    Text(
                      '${c.summary}\n${c.place}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
                        for (final t in tags.take(2))
                          AppStatusChip(
                            label: t,
                            tone: mode.tone,
                            icon: mode.icon,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SwipeButtons extends StatelessWidget {
  const SwipeButtons({super.key, required this.name, required this.onAction});
  final String name;
  final ValueChanged<SwipeAction> onAction;

  @override
  Widget build(BuildContext context) {
    Widget button(SwipeAction action, Widget child) => Expanded(
      child: Semantics(
        label: '${action == SwipeAction.like ? 'Like' : 'Pass on'} $name',
        button: true,
        excludeSemantics: true,
        onTap: () => onAction(action),
        child: child,
      ),
    );
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.sm);
    return Row(
      spacing: AppSpacing.md,
      children: [
        button(
          SwipeAction.pass,
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(padding: padding),
            onPressed: () => onAction(SwipeAction.pass),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Pass'),
          ),
        ),
        button(
          SwipeAction.like,
          FilledButton.icon(
            style: FilledButton.styleFrom(padding: padding),
            onPressed: () => onAction(SwipeAction.like),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Like'),
          ),
        ),
      ],
    );
  }
}
