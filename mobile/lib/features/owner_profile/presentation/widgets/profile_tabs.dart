import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/accessibility/reduced_motion.dart';
import '../../../../core/media/private_image.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../matches/domain/pet_match.dart';
import '../../../pets/domain/pet.dart';
import '../../../pets/presentation/pet_labels.dart';
import '../../../pets/presentation/widgets/pet_widgets.dart';

/// Tab 1: staggered editorial gallery of the owner's pets, or a clean empty prompt.
class ProfilePetsTab extends StatelessWidget {
  const ProfilePetsTab({super.key, required this.pets});

  final List<Pet> pets;

  @override
  Widget build(BuildContext context) {
    if (pets.isEmpty) {
      return _TabEmptyState(
        icon: Icons.pets_rounded,
        title: 'Add your first pet',
        message: 'Create a pet profile to showcase your companion on Pawmate.',
        actionLabel: 'Add a pet',
        onAction: () => context.push(AppRoutes.newPet),
      );
    }

    final largeText = context.largeText;
    if (largeText) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          112,
        ),
        itemCount: pets.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.smd),
        itemBuilder: (context, i) => _PetGalleryTile(pet: pets[i], height: 220),
      );
    }

    final left = <Pet>[];
    final right = <Pet>[];
    for (final (i, pet) in pets.indexed) {
      (i.isEven ? left : right).add(pet);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        112,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.smd,
        children: [
          Expanded(
            child: Column(
              spacing: AppSpacing.smd,
              children: [
                for (final (i, pet) in left.indexed)
                  _PetGalleryTile(pet: pet, height: i.isEven ? 228 : 176),
              ],
            ),
          ),
          Expanded(
            child: Column(
              spacing: AppSpacing.smd,
              children: [
                for (final (i, pet) in right.indexed)
                  _PetGalleryTile(pet: pet, height: i.isEven ? 176 : 228),
                _AddGalleryCard(
                  height: right.isEmpty ? 228 : 148,
                  onTap: () => context.push(AppRoutes.newPet),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PetGalleryTile extends StatelessWidget {
  const _PetGalleryTile({required this.pet, required this.height});

  final Pet pet;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = petPaletteFor(pet.id);
    final photoUrl = pet.photos.firstOrNull?.url;

    final hasPhoto = photoUrl != null;
    final fg = hasPhoto ? AppColors.surface : AppColors.primaryDark;
    final subFg = hasPhoto
        ? AppColors.surface.withValues(alpha: 0.9)
        : AppColors.textSecondaryStrong;

    return Semantics(
      button: true,
      label: pet.name,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: hasPhoto
              ? BorderSide.none
              : BorderSide(color: palette.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.pet(pet.id)),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!hasPhoto)
                  ColoredBox(
                    color: palette.surface,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Icon(
                          Icons.pets_rounded,
                          size: 46,
                          color: AppColors.primaryDark.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                  )
                else ...[
                  PrivateImage(
                    path: photoUrl,
                    label: 'Photo of ${pet.name}',
                    fallback: Icons.pets_outlined,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: photoScrim),
                  ),
                ],
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (pet.breedName ?? pet.speciesName case final sub?)
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(color: subFg),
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
}

class _AddGalleryCard extends StatelessWidget {
  const _AddGalleryCard({required this.height, required this.onTap});

  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Add pet',
    child: Material(
      color: AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              const Icon(
                Icons.add_rounded,
                size: 28,
                color: AppColors.primaryDark,
              ),
              Text(
                'Add pet',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Tab 2: mutual matches shown in a clean editorial grid.
class ProfileMatchesTab extends StatelessWidget {
  const ProfileMatchesTab({super.key, required this.matches});

  final List<PetMatch> matches;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return _TabEmptyState(
        icon: Icons.favorite_outline_rounded,
        title: 'No matches yet',
        message: 'Explore nearby pets to find thoughtful companions.',
        actionLabel: 'Explore Discover',
        onAction: () => context.go(AppRoutes.discover),
      );
    }

    final largeText = context.largeText;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        112,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: largeText ? 1 : 2,
        crossAxisSpacing: AppSpacing.smd,
        mainAxisSpacing: AppSpacing.smd,
        mainAxisExtent: largeText ? 220 : 196,
      ),
      itemCount: matches.length,
      itemBuilder: (context, i) {
        final match = matches[i];
        final photoUrl = match.candidate.photos.firstOrNull?.url;
        return Semantics(
          button: true,
          label: '${match.candidate.name}, ${match.mode.label}',
          child: Material(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(AppRoutes.match(match.id)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PrivateImage(
                    path: photoUrl,
                    label: 'Photo of ${match.candidate.name}',
                    fallback: Icons.pets_outlined,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: photoScrim),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          match.candidate.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            color: AppColors.surface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          match.mode.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.surface.withValues(alpha: 0.9),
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
      },
    );
  }
}

/// Tab 3: clean Free + Pawmate Plus membership overview matching the reference.
class ProfilePlanTab extends StatelessWidget {
  const ProfilePlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        112,
      ),
      children: [
        _PlanCard(
          tier: 'FREE',
          price: 'Free forever',
          subtitle: 'Everything you need to start matching responsibly.',
          features: const [
            'Pet profiles & health records',
            'Breeding, playdate & companion discovery',
            'Direct messaging with mutual matches',
          ],
          tint: AppColors.surface,
          borderColor: AppColors.border,
          badgeLabel: 'Your current plan',
        ),
        const SizedBox(height: AppSpacing.md),
        _PlanCard(
          tier: 'PAWMATE PLUS',
          price: 'Coming soon',
          subtitle: 'Deeper care tools for active pet owners and breeders.',
          features: const [
            'Priority vet-record verification',
            'Extended discovery & pedigree filters',
            'Multi-pet showcase & compatibility insights',
          ],
          tint: AppColors.accentSoft,
          borderColor: AppColors.accentTint,
          actionLabel: 'Notify me',
          onAction: () => _showWaitlistInfo(context),
        ),
      ],
    );
  }

  Future<void> _showWaitlistInfo(BuildContext context) => showAppConfirmDialog(
    context,
    title: 'Pawmate Plus is coming soon',
    message:
        'All core matching, messaging, and health-record features are free right now. We’ll let you know when Plus launches.',
    confirmLabel: 'Got it',
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.tier,
    required this.price,
    required this.subtitle,
    required this.features,
    required this.tint,
    required this.borderColor,
    this.badgeLabel,
    this.actionLabel,
    this.onAction,
  });

  final String tier;
  final String price;
  final String subtitle;
  final List<String> features;
  final Color tint;
  final Color borderColor;
  final String? badgeLabel;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: borderColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.smd,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              tier,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            Text(price, style: AppTypography.mutedSmall),
          ],
        ),
        if (badgeLabel != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              badgeLabel!,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondaryStrong,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (actionLabel != null && onAction != null)
          AppButton(
            label: actionLabel!,
            expand: false,
            onPressed: onAction,
          ),
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            for (final item in features)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  const Text('•', style: AppTypography.bodySmall),
                  Expanded(
                    child: Text(item, style: AppTypography.mutedSmall),
                  ),
                ],
              ),
          ],
        ),
      ],
    ),
  );
}

class _TabEmptyState extends StatelessWidget {
  const _TabEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.xl,
      AppSpacing.xl,
      112,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandSpot(icon),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.h2.copyWith(color: AppColors.primaryDark),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.mutedSmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(label: actionLabel, expand: false, onPressed: onAction),
      ],
    ),
  );
}
