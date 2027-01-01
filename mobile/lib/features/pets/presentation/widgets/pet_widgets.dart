import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/accessibility/reduced_motion.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../domain/pet.dart';
import '../bloc/pets_cubit.dart';
import '../pet_labels.dart';

String petHeroTag(String petId) => 'pet-hero-$petId';

/// Deterministic soft-tinted palette shared between My Pets cards and the Hero detail banner.
typedef PetCardPalette = ({Color surface, Color border, Color watermark});

const _petPalettes = <PetCardPalette>[
  (
    surface: Color(0xFFF3E2C5),
    border: Color(0xFFE7CCA0),
    watermark: Color(0x2EC89B5B),
  ),
  (
    surface: Color(0xFFD5E9DF),
    border: Color(0xFFB5DAC8),
    watermark: Color(0x2B246B55),
  ),
  (
    surface: Color(0xFFFCE0D4),
    border: Color(0xFFF4C0AA),
    watermark: Color(0x2BE0704A),
  ),
  (
    surface: Color(0xFFDCE9F4),
    border: Color(0xFFBCD4E8),
    watermark: Color(0x2B376D9A),
  ),
];

PetCardPalette petPaletteFor(String petId) {
  var hash = 0;
  for (final code in petId.codeUnits) {
    hash = (hash * 31 + code) & 0x7FFFFFFF;
  }
  return _petPalettes[hash % _petPalettes.length];
}

class PetStatusChip extends StatelessWidget {
  const PetStatusChip(this.status, {super.key});
  final PetStatus status;

  @override
  Widget build(BuildContext context) =>
      AppStatusChip(label: status.label, tone: status.tone, icon: status.icon);
}

class PetCompleteness extends StatelessWidget {
  const PetCompleteness(this.pet, {super.key});
  final Pet pet;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.smd,
    children: [
      ProgressRing(
        value: pet.completeness / 100,
        label: 'Profile completeness',
      ),
      Expanded(
        child: ExcludeSemantics(
          child: Text(
            'Profile ${pet.completeness}% complete',
            style: AppTypography.label,
          ),
        ),
      ),
    ],
  );
}

class PetModeToggles extends StatelessWidget {
  const PetModeToggles({super.key, required this.pet, required this.busy});
  final Pet pet;
  final bool busy;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final m in pet.modes)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: IconTile(m.mode.icon, tone: m.mode.tone),
          title: Text(m.mode.label),
          subtitle: Text(m.isActive ? 'On' : 'Paused'),
          value: m.isActive,
          onChanged: busy || pet.status == PetStatus.suspended
              ? null
              : (on) =>
                    context.read<PetsCubit>().toggleMode(pet.id, m.mode, on),
        ),
    ],
  );
}

class HealthRecordTile extends StatelessWidget {
  const HealthRecordTile(
    this.record, {
    super.key,
    this.onRemove,
    this.showSharing = false,
    this.onShare,
    this.onOpen,
  });
  final HealthRecord record;
  final VoidCallback? onRemove;
  final bool showSharing;
  final ValueChanged<bool>? onShare;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          record.name,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          recordMeta(context, record),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (record.notes case final notes? when onOpen == null)
          Text(notes, style: AppTypography.bodySmall),
        const SizedBox(height: 2),
        RecordStatus(record),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.smd),
      child: AppCard(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          onRemove == null ? AppSpacing.md : AppSpacing.xs,
          showSharing ? AppSpacing.xs : AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onOpen == null)
                    details
                  else
                    Semantics(
                      button: true,
                      child: InkWell(
                        onTap: onOpen,
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: details),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (showSharing)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Share in Discover',
                        style: AppTypography.bodySmall,
                      ),
                      value: record.shared,
                      onChanged: onShare,
                    ),
                ],
              ),
            ),
            if (onRemove != null)
              IconButton(
                tooltip: 'Remove ${record.name}',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

const verifiedMeaning =
    'Verified means a reviewer checked that the document matches the record. '
    'It isn’t a guarantee of health or breeding suitability.';

String recordMeta(BuildContext context, HealthRecord record) => [
  petLabel(record.type),
  if (record.recordedOn case final d?)
    MaterialLocalizations.of(context).formatShortDate(d),
  record.issuer,
].nonNulls.join(' · ');

class RecordStatus extends StatelessWidget {
  const RecordStatus(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (record.source) {
      'professionally_verified' => (AppTone.verified, Icons.verified_rounded),
      'document_uploaded' => (AppTone.brand, Icons.attach_file_rounded),
      _ => (AppTone.neutral, Icons.person_outline_rounded),
    };
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        AppStatusChip(label: petLabel(record.source), tone: tone, icon: icon),
        if (!const {'not_submitted', 'verified'}.contains(record.verification))
          AppStatusChip(
            label: petLabel(record.verification),
            tone: record.inReview ? AppTone.info : AppTone.warning,
            icon: switch (record.verification) {
              'submitted' => Icons.schedule_rounded,
              'under_review' => Icons.manage_search_rounded,
              'rejected' => Icons.cancel_outlined,
              'expired' => Icons.event_busy_outlined,
              'revoked' => Icons.gpp_bad_outlined,
              _ => null,
            },
          ),
      ],
    );
  }
}

class NoRecords extends StatelessWidget {
  const NoRecords({super.key});

  @override
  Widget build(BuildContext context) => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: AppStatusChip(
      label: 'Not provided',
      icon: Icons.help_outline_rounded,
    ),
  );
}

/// Shows failed actions from [PetsCubit] on whichever pet screen is visible.
class PetsErrorListener extends StatelessWidget {
  const PetsErrorListener({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<PetsCubit, PetsState>(
    listenWhen: (a, b) =>
        b.actionFailure != null && a.actionFailure != b.actionFailure,
    listener: (context, state) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.actionFailure.summary!)));
      context.read<PetsCubit>().clearActionFailure();
    },
    child: child,
  );
}

/// Swipeable photos with page dots.
class PetGallery extends StatefulWidget {
  const PetGallery({super.key, required this.name, required this.photos});
  final String name;
  final List<PetPhoto> photos;

  @override
  State<PetGallery> createState() => _PetGalleryState();
}

class _PetGalleryState extends State<PetGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final name = widget.name;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.deck),
      child: AspectRatio(
        aspectRatio: 1,
        child: photos.isEmpty
            ? PrivateImage(
                path: null,
                label: 'No photo of $name',
                fallback: Icons.pets_outlined,
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  PageView(
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final (i, p) in photos.indexed)
                        PrivateImage(
                          path: p.url,
                          label: 'Photo ${i + 1} of ${photos.length} of $name',
                        ),
                    ],
                  ),
                  if (photos.length > 1)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: ExcludeSemantics(
                        child: Container(
                          margin: const EdgeInsets.all(AppSpacing.smd),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.scrim.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              for (var i = 0; i < photos.length; i++)
                                Container(
                                  width: i == _page ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface.withValues(
                                      alpha: i == _page ? 1 : 0.6,
                                    ),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Two-column deep-tinted stat cards with circular white icon badges.
class PetStatPair extends StatelessWidget {
  const PetStatPair({
    super.key,
    required this.left,
    required this.right,
  });

  final ({IconData icon, String label, String value}) left;
  final ({IconData icon, String label, String value}) right;

  Widget _tile(({IconData icon, String label, String value}) stat) => AppCard(
    color: AppColors.surfaceDeep,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.smd,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            PillIconBadge(stat.icon, size: 36),
            Expanded(
              child: Text(
                stat.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primaryTint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        Text(
          stat.value,
          style: AppTypography.h2.copyWith(
            color: AppColors.surface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (context.largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.smd,
        children: [_tile(left), _tile(right)],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.smd,
        children: [
          Expanded(child: _tile(left)),
          Expanded(child: _tile(right)),
        ],
      ),
    );
  }
}

/// Deep-tinted rounded bio card matching the pet detail layout.
class PetAboutCard extends StatelessWidget {
  const PetAboutCard({
    super.key,
    required this.bio,
    this.subtitle,
  });

  final String bio;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.surfaceDeep,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            'About',
            style: AppTypography.h3.copyWith(color: AppColors.surface),
          ),
        ),
        Text(
          bio,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.surface,
            height: 1.5,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Text(
            subtitle!,
            style: AppTypography.caption.copyWith(
              color: AppColors.primaryTint,
            ),
          ),
      ],
    ),
  );
}

enum _Step { done, current, todo, stopped }

/// Record added, document attached, review, decision.
class VerificationTimeline extends StatelessWidget {
  const VerificationTimeline(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final attached = r.documents.isNotEmpty || r.source != 'owner_provided';
    final decided = !r.inReview && r.verification != 'not_submitted';
    final steps = [
      ('Record added', _Step.done),
      ('Document attached', attached ? _Step.done : _Step.todo),
      (
        'Review',
        r.inReview
            ? _Step.current
            : decided
            ? _Step.done
            : _Step.todo,
      ),
      (
        r.isVerified
            ? 'Approved'
            : decided
            ? petLabel(r.verification)
            : 'Decision',
        r.isVerified
            ? _Step.done
            : decided
            ? _Step.stopped
            : _Step.todo,
      ),
    ];
    return Column(
      children: [
        for (final (i, (label, step)) in steps.indexed)
          _row(label, step, last: i == steps.length - 1),
      ],
    );
  }

  Widget _row(String label, _Step step, {required bool last}) {
    final (icon, color, meaning) = switch (step) {
      _Step.done => (
        last ? Icons.verified_rounded : Icons.check_circle_rounded,
        AppColors.primary,
        'Done',
      ),
      _Step.current => (Icons.timelapse_rounded, AppColors.info, 'In progress'),
      _Step.stopped => (
        Icons.error_rounded,
        AppColors.warning,
        'Needs attention',
      ),
      _Step.todo => (
        Icons.radio_button_unchecked_rounded,
        AppColors.controlBorder,
        'Not started',
      ),
    };
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.smd,
          children: [
            Column(
              children: [
                Icon(icon, color: color, size: 22, semanticLabel: meaning),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      constraints: const BoxConstraints(minHeight: 14),
                      color: step == _Step.done
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 1, bottom: last ? 0 : 14),
                child: Text(
                  label,
                  style: step == _Step.todo
                      ? AppTypography.mutedSmall
                      : AppTypography.label,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
