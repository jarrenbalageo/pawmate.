import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/form_parts.dart';
import '../../domain/pet.dart';
import '../bloc/pets_cubit.dart';
import '../pet_labels.dart';
import '../widgets/editor_fields.dart';
import '../widgets/pet_widgets.dart';

class PetDetailPage extends StatelessWidget {
  const PetDetailPage({super.key, required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetsCubit>();
    return BlocBuilder<PetsCubit, PetsState>(
      builder: (context, state) {
        final pet = state.pets?.where((p) => p.id == petId).firstOrNull;
        if (pet != null) {
          return _body(context, pet, state.busy.contains(petId));
        }
        return Scaffold(
          appBar: AppBar(),
          body: switch (state) {
            PetsState(loadFailure: final f?) => AppErrorState(
              failure: f,
              onRetry: cubit.load,
            ),
            PetsState(pets: null) => const AppLoadingState(),
            _ => AppEmptyState(
              icon: Icons.pets_outlined,
              title: 'Pet not found',
              message: 'This profile may have been deleted.',
              actionLabel: 'Back to My Pets',
              onAction: () => context.go(AppRoutes.myPets),
            ),
          },
        );
      },
    );
  }

  Widget _body(BuildContext context, Pet pet, bool busy) {
    final cubit = context.read<PetsCubit>();
    final editable = pet.status != PetStatus.suspended;
    final muted = AppTypography.body.copyWith(color: AppColors.textSecondary);
    final ageText = petAge(pet) ?? 'Not set';
    final sizeText = pet.size != null ? petLabel(pet.size!) : 'Not set';
    final placeLine = [
      petSummary(pet),
      pet.city ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');

    return AppPage(
      appBarTitle: pet.name,
      appBarSubtitle: pet.breedName ?? pet.speciesName,
      actions: [
        if (editable)
          AppButton(
            label: 'Edit profile',
            icon: Icons.edit_outlined,
            onPressed: () => context.push(AppRoutes.editPet(pet.id)),
          ),
        if (editable && pet.isComplete)
          AppButton(
            label: pet.status == PetStatus.active
                ? 'Pause profile'
                : 'Activate profile',
            variant: AppButtonVariant.secondary,
            isLoading: busy,
            onPressed: () => cubit.setStatus(
              pet.id,
              pet.status == PetStatus.active
                  ? PetStatus.paused
                  : PetStatus.active,
            ),
          ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: busy ? null : () => _delete(context, pet),
          child: const Text('Delete profile'),
        ),
      ],
      children: [
        if (pet.photos.isNotEmpty) ...[
          PetGallery(name: pet.name, photos: pet.photos),
          const SizedBox(height: AppSpacing.md),
        ],
        PetStatPair(
          left: (icon: Icons.cake_outlined, label: 'Age', value: ageText),
          right: (
            icon: Icons.straighten_rounded,
            label: 'Size',
            value: sizeText,
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        PetAboutCard(
          bio: pet.bio ?? 'No description yet.',
          subtitle: placeLine,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            PetStatusChip(pet.status),
            if (pet.activity case final a?)
              AppStatusChip(
                label: '${petLabel(a)} activity',
                icon: Icons.directions_run_rounded,
              ),
            for (final t in pet.temperament)
              AppStatusChip(
                label: petLabel(t),
                tone: AppTone.brand,
                icon: Icons.tag_rounded,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PetCompleteness(pet),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (pet.missingFields.isNotEmpty && editable)
          FormSection(
            title: 'Still needed',
            child: MissingFields(
              fields: pet.missingFields,
              onTap: (field) =>
                  context.push(AppRoutes.editPet(pet.id, step: field)),
            ),
          ),
        FormSection(
          title: 'Modes',
          child: pet.modes.isEmpty
              ? Text('No modes chosen yet.', style: muted)
              : AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: PetModeToggles(pet: pet, busy: busy),
                ),
        ),
        FormSection(
          title: 'Health records',
          note: pet.healthRecords.isEmpty ? null : 'Private until you share them. Sharing shows the name, type, date, and status.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pet.healthRecords.isEmpty) const NoRecords(),
              for (final r in pet.healthRecords)
                HealthRecordTile(
                  r,
                  onOpen: () => context.push(AppRoutes.record(pet.id, r.id)),
                  showSharing: editable || r.shared,
                  onShare: busy
                      ? null
                      : (on) => cubit.shareRecord(pet.id, r.id, on),
                ),
              if (editable)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () =>
                        context.push(AppRoutes.editPet(pet.id, step: 'review')),
                    child: const Text('Manage health records'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, Pet pet) async {
    final cubit = context.read<PetsCubit>();
    final router = GoRouter.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete ${pet.name}’s profile?',
      message: 'This permanently removes the profile, photos, and records.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed && await cubit.delete(pet.id)) router.go(AppRoutes.myPets);
  }
}
