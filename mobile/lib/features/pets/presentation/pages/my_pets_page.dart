import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../domain/pet.dart';
import '../bloc/pets_cubit.dart';
import '../pet_labels.dart';
import '../widgets/pet_widgets.dart';

class MyPetsPage extends StatelessWidget {
  const MyPetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetsCubit>();
    return BlocBuilder<PetsCubit, PetsState>(
      builder: (context, state) {
        final pets = state.pets;
        return Scaffold(
          appBar: TabHeader(
            'My Pets',
            actions: [
              if (pets != null && pets.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => context.push(AppRoutes.newPet),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add pet'),
                  ),
                ),
            ],
          ),
          body: switch (state) {
            PetsState(loadFailure: final failure?) => AppErrorState(
              failure: failure,
              onRetry: cubit.load,
            ),
            _ when pets == null => const AppLoadingState(),
            _ when pets.isEmpty => AppEmptyState(
              icon: Icons.pets_outlined,
              title: 'Add your first pet',
              message:
                  'Create a profile so other owners can get to know your pet.',
              actionLabel: 'Add a pet',
              onAction: () => context.push(AppRoutes.newPet),
            ),
            _ => RefreshIndicator(
              onRefresh: cubit.load,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.smd,
                      AppSpacing.page,
                      AppSpacing.lg,
                    ),
                    itemCount: pets.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => _PetCard(
                      key: ValueKey(pets[i].id),
                      pet: pets[i],
                      busy: state.busy.contains(pets[i].id),
                    ),
                  ),
                ),
              ),
            ),
          },
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({super.key, required this.pet, required this.busy});
  final Pet pet;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final summary = petSummary(pet);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.push(AppRoutes.pet(pet.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.tile),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: PrivateImage(
                        path: pet.photos.firstOrNull?.url,
                        label: 'Photo of ${pet.name}',
                        fallback: Icons.pets_outlined,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.xs,
                          children: [
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(pet.name, style: AppTypography.h2),
                                PetStatusChip(pet.status),
                              ],
                            ),
                            if (summary.isNotEmpty)
                              Text(summary, style: AppTypography.mutedSmall),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                PetCompleteness(pet),
                if (pet.modes.isNotEmpty) const Divider(),
                PetModeToggles(pet: pet, busy: busy),
                if (pet.status != PetStatus.suspended)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.primarySoft,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onPressed: () =>
                            context.push(AppRoutes.editPet(pet.id)),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.primarySoft,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onPressed: () => context.push(
                          AppRoutes.editPet(pet.id, step: 'review'),
                        ),
                        icon: const Icon(
                          Icons.medical_information_outlined,
                          size: 18,
                        ),
                        label: const Text('Health records'),
                      ),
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
