import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/form_parts.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
import '../../pets/presentation/widgets/pet_widgets.dart';
import '../../safety/domain/safety.dart';
import '../../safety/presentation/safety_actions.dart';
import '../domain/discovery.dart';
import 'candidate_widgets.dart';

typedef CandidateArgs = ({Candidate candidate, PetMode mode, String petName});

class CandidatePage extends StatelessWidget {
  const CandidatePage(
    this.args, {
    super.key,
    this.canSwipe = false,
    this.menu,
    this.action,
  });
  final CandidateArgs args;

  /// Pops with the chosen action.
  final bool canSwipe;
  final Widget? menu;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final (:candidate, :mode, :petName) = args;
    final c = candidate;
    final muted = AppTypography.muted;
    final details = {
      for (final key in c.details.keys)
        if (c.detailValues(key) case final v when v.isNotEmpty) key: v,
    };

    final ageText = ageLabel(c.ageMonths, c.ageConfidence) ?? 'Unknown';
    final sizeText = petLabel(c.size);

    return AppPage(
      appBarTitle: c.name,
      appBarSubtitle: c.breed,
      appBarActions: [
        menu ??
            SafetyMenu(
              subject: (type: SubjectType.pet, id: c.id),
              ownerName: c.ownerName,
              onBlocked: () {
                if (context.mounted) context.go(AppRoutes.discover);
              },
            ),
      ],
      bottomBar: canSwipe
          ? SwipeButtons(
              name: c.name,
              mode: mode,
              onAction: (a) => Navigator.of(context).pop(a),
            )
          : action,
      children: [
        PetGallery(name: c.name, photos: c.photos),
        const SizedBox(height: AppSpacing.md),
        PetStatPair(
          left: (
            icon: Icons.cake_outlined,
            label: 'Age',
            value: ageText,
          ),
          right: (
            icon: Icons.straighten_rounded,
            label: 'Size',
            value: sizeText,
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        PetAboutCard(
          bio: c.bio,
          subtitle: '${c.summary} · ${c.place}',
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppStatusChip(
              label: mode.label,
              tone: mode.tone,
              icon: mode.icon,
            ),
            AppStatusChip(
              label: '${petLabel(c.activity)} activity',
              icon: Icons.directions_run_rounded,
            ),
            for (final t in c.temperament)
              AppStatusChip(
                label: petLabel(t),
                tone: mode.tone,
                icon: Icons.tag_rounded,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FormSection(title: 'Fit with $petName', child: _FitPanel(c, mode)),
        FormSection(
          title: '${mode.label} details',
          child: details.isEmpty
              ? Text('Not provided.', style: muted)
              : AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      for (final d in details.entries)
                        _Pair(
                          petLabel(d.key),
                          d.value.map(candidateLabel).join(', '),
                        ),
                    ],
                  ),
                ),
        ),
        FormSection(
          title: 'Health records',
          note: c.healthRecords.any((r) => r.isVerified)
              ? verifiedMeaning
              : null,
          child: c.healthRecords.isEmpty
              ? const NoRecords()
              : Column(
                  children: [
                    for (final r in c.healthRecords) HealthRecordTile(r),
                  ],
                ),
        ),
        FormSection(
          title: 'Owner',
          child: AppCard(
            color: AppColors.sandSoft,
            child: Row(
              spacing: AppSpacing.md,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.sand,
                    foregroundColor: AppColors.sandInk,
                    child: Text(
                      c.ownerName.characters.firstOrNull?.toUpperCase() ?? '',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.sandInk,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(c.ownerName, style: AppTypography.h3),
                      if (c.ownerVerified)
                        const AppStatusChip(
                          label: 'Identity verified',
                          tone: AppTone.verified,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FitPanel extends StatelessWidget {
  const _FitPanel(this.c, this.mode);
  final Candidate c;
  final PetMode mode;

  @override
  Widget build(BuildContext context) {
    final style = mode.style;
    final next = switch ((c.fit, mode)) {
      (FitStatus.vetReview, _) =>
        'Talk to a veterinarian before making any plans.',
      (_, PetMode.breeding) =>
        'Ask the owner for relevant records and consult a veterinarian.',
      (FitStatus.moreInfo, _) =>
        'Ask the owner about anything missing before you meet.',
      (_, PetMode.playdate) => 'Arrange a supervised first playdate in public.',
      (_, PetMode.companion) => 'Plan a short, supervised first introduction.',
    };
    return AppCard(
      color: style.surface,
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: FitChip(c.fit),
                    ),
                  ),
                ),
                for (final w in c.warnings)
                  AppBanner(message: w, tone: AppTone.warning),
                for (final (outcome, title) in const [
                  (FactorOutcome.match, 'What fits'),
                  (FactorOutcome.mismatch, 'What differs'),
                  (FactorOutcome.unknown, 'What’s missing'),
                ])
                  if (c.factors.where((f) => f.outcome == outcome).toList()
                      case final group when group.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: AppTypography.label.copyWith(color: style.ink),
                      ),
                    ),
                    for (final f in group) _FactorRow(f),
                  ],
                Text(c.disclaimer, style: AppTypography.mutedSmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.smd,
              children: [
                IconTile(Icons.arrow_forward_rounded, tone: mode.tone),
                Expanded(child: _Pair('Next step', next)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
      ),
      Text(value, style: AppTypography.mutedSmall),
    ],
  );
}

class _FactorRow extends StatelessWidget {
  const _FactorRow(this.factor);
  final FitFactor factor;

  @override
  Widget build(BuildContext context) {
    final (icon, color, meaning) = switch (factor.outcome) {
      FactorOutcome.match => (
        Icons.check_circle_rounded,
        AppColors.successText,
        'Matches',
      ),
      FactorOutcome.mismatch => (
        Icons.remove_circle_rounded,
        AppColors.warningText,
        'Differs',
      ),
      FactorOutcome.unknown => (
        Icons.help_outline_rounded,
        AppColors.textSecondaryStrong,
        'Unknown',
      ),
    };
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.smd,
        children: [
          Icon(icon, color: color, size: 22, semanticLabel: meaning),
          Expanded(child: _Pair(factor.label, factor.detail)),
        ],
      ),
    );
  }
}
