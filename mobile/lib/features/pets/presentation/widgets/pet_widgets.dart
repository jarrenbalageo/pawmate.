import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../domain/pet.dart';
import '../bloc/pets_cubit.dart';
import '../pet_labels.dart';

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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      ExcludeSemantics(
        child: Text(
          'Profile ${pet.completeness}% complete',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondaryStrong,
          ),
        ),
      ),
      ProgressBar(value: pet.completeness / 100, label: 'Profile completeness'),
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
          secondary: Icon(m.mode.icon, color: m.mode.tone.foreground),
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
        RecordStatus(record),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
      'professionally_verified' => (AppTone.success, Icons.verified_outlined),
      'document_uploaded' => (AppTone.brand, Icons.description_outlined),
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
            icon: record.inReview ? Icons.schedule_rounded : null,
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
