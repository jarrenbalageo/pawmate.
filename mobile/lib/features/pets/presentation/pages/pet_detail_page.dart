import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/accessibility/reduced_motion.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_button.dart';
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
          return _PetProfileBody(pet: pet, busy: state.busy.contains(petId));
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Pet Profile')),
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
}

class _PetProfileBody extends StatelessWidget {
  const _PetProfileBody({required this.pet, required this.busy});

  final Pet pet;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PetsCubit>();
    final editable = pet.status != PetStatus.suspended;
    final palette = petPaletteFor(pet.id);
    final rows = _detailRows(pet);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.background,
        title: Text(
          'Pet Profile',
          style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (editable)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accentInk,
                minimumSize: const Size(AppSpacing.minTouchTarget, 48),
              ),
              onPressed: () => context.push(AppRoutes.editPet(pet.id)),
              child: const Text('Edit'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroBanner(pet: pet, palette: palette),
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                        bottom: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.lg,
                      AppSpacing.page,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          spacing: AppSpacing.sm,
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  pet.name,
                                  style: AppTypography.h1.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ),
                            if (editable)
                              IconButton(
                                tooltip: 'Edit ${pet.name}',
                                onPressed: () =>
                                    context.push(AppRoutes.editPet(pet.id)),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            PetStatusChip(pet.status),
                            for (final t in pet.temperament)
                              AppStatusChip(
                                label: petLabel(t),
                                tone: AppTone.brand,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final (i, row) in rows.indexed) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              color: AppColors.hairline,
                            ),
                          _DetailRow(label: row.$1, value: row.$2),
                        ],
                        if (pet.bio case final bio? when bio.trim().isNotEmpty) ...[
                          const Divider(height: 1, color: AppColors.hairline),
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: AppSpacing.xs,
                              children: [
                                Text(
                                  'About',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  bio,
                                  style: AppTypography.body.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    0,
                    AppSpacing.page,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                            onTap: (field) => context.push(
                              AppRoutes.editPet(pet.id, step: field),
                            ),
                          ),
                        ),
                      FormSection(
                        title: 'Modes',
                        child: pet.modes.isEmpty
                            ? Text(
                                'No modes chosen yet.',
                                style: AppTypography.muted,
                              )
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
                        note: pet.healthRecords.isEmpty
                            ? null
                            : 'Private until you share them. Sharing shows the name, type, date, and status.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (pet.healthRecords.isEmpty) const NoRecords(),
                            for (final r in pet.healthRecords)
                              HealthRecordTile(
                                r,
                                onOpen: () => context.push(
                                  AppRoutes.record(pet.id, r.id),
                                ),
                                showSharing: editable || r.shared,
                                onShare: busy
                                    ? null
                                    : (on) =>
                                          cubit.shareRecord(pet.id, r.id, on),
                              ),
                            if (editable)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  onPressed: () => context.push(
                                    AppRoutes.editPet(pet.id, step: 'review'),
                                  ),
                                  child: const Text('Manage health records'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.sm,
                        children: [
                          if (editable)
                            AppButton(
                              label: 'Edit profile',
                              icon: Icons.edit_outlined,
                              onPressed: () =>
                                  context.push(AppRoutes.editPet(pet.id)),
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
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                            onPressed: busy
                                ? null
                                : () => _delete(context, pet),
                            child: const Text('Delete profile'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<(String, String)> _detailRows(Pet pet) {
    final dob = pet.dateOfBirth;
    final dobText = dob == null
        ? null
        : '${dob.day.toString().padLeft(2, '0')}/'
              '${dob.month.toString().padLeft(2, '0')}/'
              '${dob.year}';
    return [
      if (pet.speciesName case final s?) ('Pet', s),
      if (pet.breedName case final b?) ('Breed', b),
      if (pet.sex case final sex? when sex != 'unknown')
        ('Gender', petLabel(sex)),
      if (dobText != null && pet.ageConfidence == 'exact')
        ('Date of birth', dobText),
      if (petAge(pet) case final age?) ('Age', age),
      if (pet.size case final size?) ('Size', petLabel(size)),
      if (pet.activity case final a?) ('Activity', petLabel(a)),
      if (pet.city case final c? when c.isNotEmpty) ('Location', c),
    ];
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

class _HeroBanner extends StatefulWidget {
  const _HeroBanner({required this.pet, required this.palette});

  final Pet pet;
  final PetCardPalette palette;

  @override
  State<_HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<_HeroBanner> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.pet.photos;
    return Container(
      height: 290,
      color: widget.palette.surface,
      child: Hero(
        tag: petHeroTag(widget.pet.id),
        child: photos.isEmpty
            ? ColoredBox(
                color: widget.palette.surface,
                child: Center(
                  child: Icon(
                    Icons.pets_rounded,
                    size: 64,
                    color: AppColors.primaryDark.withValues(alpha: 0.35),
                  ),
                ),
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
                          label:
                              'Photo ${i + 1} of ${photos.length} of ${widget.pet.name}',
                        ),
                    ],
                  ),
                  if (photos.length > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 34,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.scrim.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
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
                    ),
                ],
              ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final labelWidget = Text(
      label,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
    final valueWidget = Text(
      value,
      textAlign: context.largeText ? TextAlign.start : TextAlign.end,
      style: AppTypography.body.copyWith(
        color: AppColors.primaryDark,
        fontWeight: FontWeight.w600,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: context.largeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [labelWidget, valueWidget],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpacing.md,
              children: [
                labelWidget,
                Expanded(child: valueWidget),
              ],
            ),
    );
  }
}
