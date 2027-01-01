import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/accessibility/reduced_motion.dart';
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
          appBar: const TabHeader('My Pets'),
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
            _ => _PetGrid(pets: pets, onRefresh: cubit.load),
          },
        );
      },
    );
  }
}

class _PetGrid extends StatelessWidget {
  const _PetGrid({required this.pets, required this.onRefresh});

  final List<Pet> pets;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final largeText = context.largeText;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = largeText || constraints.maxWidth < 310 ? 1 : 2;
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.smd,
                  AppSpacing.page,
                  112,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  mainAxisExtent: largeText ? 310 : 250,
                ),
                itemCount: pets.length + 1,
                itemBuilder: (context, i) => i < pets.length
                    ? _PetGridCard(
                        key: ValueKey(pets[i].id),
                        pet: pets[i],
                      )
                    : _AddPetTile(
                        onTap: () => context.push(AppRoutes.newPet),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PetGridCard extends StatelessWidget {
  const _PetGridCard({super.key, required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final palette = petPaletteFor(pet.id);
    final tags = _specTags(pet);
    final photoUrl = pet.photos.firstOrNull?.url;

    return Semantics(
      button: true,
      label: '${pet.name}, ${pet.status.label}',
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.border, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.pet(pet.id)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _CardPawWatermark(palette.watermark),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: petHeroTag(pet.id),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: photoUrl == null
                                  ? ColoredBox(
                                      color: AppColors.surface.withValues(
                                        alpha: 0.6,
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.pets_rounded,
                                          size: 46,
                                          color: AppColors.primaryDark
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                    )
                                  : PrivateImage(
                                      path: photoUrl,
                                      label: 'Photo of ${pet.name}',
                                      fallback: Icons.pets_outlined,
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: _StatusPill(pet.status),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            pet.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h3.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (tags.isNotEmpty)
                            Wrap(
                              spacing: 5,
                              runSpacing: 5,
                              children: [
                                for (final tag in tags) _SpecChip(tag),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _specTags(Pet pet) {
    final months = pet.ageInMonths(DateTime.now());
    final shortAge = months == null
        ? null
        : months < 12
        ? '${months}mo'
        : months % 12 == 0
        ? '${months ~/ 12}yr'
        : '${months ~/ 12}yr ${months % 12}mo';
    return [
      if (pet.sex case final sex? when sex != 'unknown') petLabel(sex),
      if (pet.size case final size?) petLabel(size),
      ?shortAge,
    ].take(3).toList();
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);

  final PetStatus status;

  @override
  Widget build(BuildContext context) {
    final dotColor = switch (status) {
      PetStatus.active => AppColors.success,
      PetStatus.draft => AppColors.warning,
      PetStatus.paused => AppColors.controlBorder,
      PetStatus.suspended => AppColors.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          Text(
            status.label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.caption.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    ),
  );
}

class _AddPetTile extends StatelessWidget {
  const _AddPetTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Add pet',
    child: Material(
      color: AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.smd,
          children: [
            ExcludeSemantics(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.pets_rounded,
                    size: 54,
                    color: AppColors.primaryDark.withValues(alpha: 0.24),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: AppColors.surface,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Add Pet',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondaryStrong,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CardPawWatermark extends CustomPainter {
  const _CardPawWatermark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas
      ..save()
      ..translate(size.width * 0.84, size.height * 0.84)
      ..rotate(-0.32);
    const r = 24.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, r * 0.26),
        width: r * 1.15,
        height: r * 0.92,
      ),
      paint,
    );
    for (final (dx, dy) in [
      (-0.58, -0.35),
      (-0.2, -0.6),
      (0.2, -0.6),
      (0.58, -0.35),
    ]) {
      canvas.drawCircle(Offset(dx * r, dy * r), r * 0.23, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CardPawWatermark old) => old.color != color;
}
