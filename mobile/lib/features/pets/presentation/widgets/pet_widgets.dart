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
  });
  final HealthRecord record;
  final VoidCallback? onRemove;
  final bool showSharing;
  final ValueChanged<bool>? onShare;

  @override
  Widget build(BuildContext context) {
    final meta = [
      petLabel(record.type),
      if (record.recordedOn case final d?)
        MaterialLocalizations.of(context).formatShortDate(d),
      record.issuer,
    ].nonNulls.join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  record.name,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  meta,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (record.notes case final notes?)
                  Text(notes, style: AppTypography.bodySmall),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppStatusChip(
                      label: petLabel(record.source),
                      tone: record.source == 'professionally_verified'
                          ? AppTone.success
                          : AppTone.neutral,
                      icon: Icons.person_outline_rounded,
                    ),
                    if (record.verification != 'not_submitted')
                      AppStatusChip(
                        label: petLabel(record.verification),
                        tone: record.verification == 'verified'
                            ? AppTone.success
                            : AppTone.info,
                      ),
                  ],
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
