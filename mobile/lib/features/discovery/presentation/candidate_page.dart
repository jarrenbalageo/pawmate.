import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/media/private_image.dart';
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
    final muted = AppTypography.body.copyWith(color: AppColors.textSecondary);
    final details = {
      for (final key in c.details.keys)
        if (c.detailValues(key) case final v when v.isNotEmpty) key: v,
    };

    return AppPage(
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
              onAction: (a) => Navigator.of(context).pop(a),
            )
          : action,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: c.photos.isEmpty
                ? PrivateImage(
                    path: null,
                    label: 'No photo of ${c.name}',
                    fallback: Icons.pets_outlined,
                  )
                : PageView(
                    children: [
                      for (final (i, p) in c.photos.indexed)
                        PrivateImage(
                          path: p.url,
                          label:
                              'Photo ${i + 1} of ${c.photos.length} of ${c.name}',
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(header: true, child: Text(c.name, style: AppTypography.h1)),
        Text('${c.summary}\n${c.place}', style: muted),
        const SizedBox(height: AppSpacing.md),
        Text(c.bio, style: AppTypography.body),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppStatusChip(
              label: '${petLabel(c.size)} size',
              icon: Icons.straighten_rounded,
            ),
            AppStatusChip(
              label: '${petLabel(c.activity)} activity',
              icon: Icons.directions_run_rounded,
            ),
            for (final t in c.temperament)
              AppStatusChip(
                label: petLabel(t),
                tone: AppTone.brand,
                icon: Icons.tag_rounded,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FormSection(
          title: 'Fit with $petName',
          child: AppCard(
            color: mode == PetMode.companion ? AppColors.surfaceMuted : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                FitChip(c.fit),
                for (final w in c.warnings)
                  AppBanner(message: w, tone: AppTone.warning),
                for (final f in c.factors) _FactorRow(f),
                Text(
                  c.disclaimer,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondaryStrong,
                  ),
                ),
              ],
            ),
          ),
        ),
        FormSection(
          title: '${mode.label} details',
          child: details.isEmpty
              ? Text('Not provided.', style: muted)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final d in details.entries)
                      _Pair(
                        petLabel(d.key),
                        d.value.map(candidateLabel).join(', '),
                      ),
                  ],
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
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(c.ownerName, style: AppTypography.body),
              if (c.ownerVerified)
                const AppStatusChip(
                  label: 'Identity verified',
                  tone: AppTone.success,
                ),
            ],
          ),
        ),
      ],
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
      Text(
        value,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondaryStrong,
        ),
      ),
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
        Icons.check_circle_outline_rounded,
        AppColors.successText,
        'Matches',
      ),
      FactorOutcome.mismatch => (
        Icons.remove_circle_outline_rounded,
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
        spacing: 12,
        children: [
          Icon(icon, color: color, size: 22, semanticLabel: meaning),
          Expanded(child: _Pair(factor.label, factor.detail)),
        ],
      ),
    );
  }
}
