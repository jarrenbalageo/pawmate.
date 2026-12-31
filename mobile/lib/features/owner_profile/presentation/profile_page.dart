import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../authentication/domain/entities/auth_user.dart';
import '../../authentication/presentation/bloc/session_cubit.dart';
import '../../authentication/presentation/widgets/account_controls.dart';
import '../../authentication/presentation/widgets/logout_button.dart';
import '../../onboarding/presentation/pages/policy_page.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/bloc/pets_cubit.dart';
import '../domain/owner_profile.dart';

// TODO(settings): notification preferences.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final profile = user.profile!;
    final pets = context.watch<PetsCubit>().state.pets ?? const <Pet>[];
    final (statusLabel, tone, statusIcon) = switch (profile.identityStatus) {
      'verified' => (
        'Identity checked',
        AppTone.verified,
        Icons.verified_rounded,
      ),
      'submitted' || 'under_review' => (
        'Identity check pending',
        AppTone.info,
        Icons.schedule_rounded,
      ),
      _ => ('Identity not checked', AppTone.neutral, Icons.badge_outlined),
    };
    return Scaffold(
      appBar: const TabHeader('Profile'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.lg,
            ),
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: () => context.push(AppRoutes.editProfile),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.smd,
                  children: [
                    Row(
                      spacing: AppSpacing.md,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(2.5),
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: PrivateImage(
                              path: profile.photoUrl,
                              label: 'Your profile photo',
                              fallback: Icons.person_outline_rounded,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                profile.displayName,
                                style: AppTypography.h2.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${profile.city} · ${user.email}',
                                style: AppTypography.mutedSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        const AppStatusChip(
                          label: 'Email verified',
                          tone: AppTone.success,
                        ),
                        AppStatusChip(
                          label: statusLabel,
                          tone: tone,
                          icon: statusIcon,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: const Text('Your pets', style: AppTypography.h2),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.myPets),
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _YourPetsStrip(pets: pets),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  children: [
                    ListTile(
                      leading: const IconTile(Icons.edit_outlined),
                      title: const Text('Edit profile'),
                      subtitle: Text(
                        profile.precision == LocationPrecision.city
                            ? 'Others see your city or area'
                            : 'Others see an approximate distance',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.editProfile),
                    ),
                    if (user.healthConsent != null)
                      _HealthConsentSwitch(granted: user.healthConsentGranted),
                    ListTile(
                      leading: const IconTile(Icons.block_rounded),
                      title: const Text('Blocked accounts'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.blocked),
                    ),
                    ExportDataTile(email: user.email),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  children: [
                    for (final policy in Policy.values)
                      ListTile(
                        title: Text(policy.title),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.policy(policy.id)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const LogoutButton(),
              const DeleteAccountButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _YourPetsStrip extends StatelessWidget {
  const _YourPetsStrip({required this.pets});
  final List<Pet> pets;

  Widget _petCard(BuildContext context, Pet pet, {required bool featured}) {
    final fg = featured ? AppColors.surface : AppColors.textPrimary;
    final sub = featured ? AppColors.primaryTint : AppColors.textSecondary;
    return AppCard(
      color: featured ? AppColors.primaryDark : AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.push(AppRoutes.pet(pet.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.smd,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: ClipOval(
                  child: PrivateImage(
                    path: pet.photos.firstOrNull?.thumbnailUrl,
                    label: 'Photo of ${pet.name}',
                    fallback: Icons.pets_outlined,
                  ),
                ),
              ),
              const Spacer(),
              Icon(Icons.more_horiz_rounded, color: sub, size: 20),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                pet.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.h3.copyWith(color: fg),
              ),
              Text(
                pet.breedName ?? pet.speciesName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: sub),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (pets.isEmpty) {
      return AppCard(
        color: AppColors.primaryDark,
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => context.push(AppRoutes.newPet),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            const IconTile(Icons.add_rounded, tone: AppTone.brand),
            Expanded(
              child: Text(
                'Add your first pet',
                style: AppTypography.h3.copyWith(color: AppColors.surface),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.surface),
          ],
        ),
      );
    }
    final addCard = AppCard(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.push(AppRoutes.newPet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.smd,
        children: [
          const IconTile(Icons.add_rounded, tone: AppTone.brand),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              const Text(
                'Add pet',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.h3,
              ),
              Text(
                'New profile',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (context.largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.smd,
        children: [
          for (final (i, pet) in pets.indexed)
            _petCard(context, pet, featured: i == 0),
          addCard,
        ],
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.smd,
          children: [
            for (final (i, pet) in pets.indexed)
              SizedBox(
                width: 164,
                child: _petCard(context, pet, featured: i == 0),
              ),
            SizedBox(width: 164, child: addCard),
          ],
        ),
      ),
    );
  }
}

class _HealthConsentSwitch extends StatefulWidget {
  const _HealthConsentSwitch({required this.granted});
  final bool granted;

  @override
  State<_HealthConsentSwitch> createState() => _HealthConsentSwitchState();
}

class _HealthConsentSwitchState extends State<_HealthConsentSwitch> {
  bool _busy = false;

  Future<void> _set(bool on) async {
    final session = context.read<SessionCubit>();
    final pets = context.read<PetsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showAppConfirmDialog(
      context,
      title: on ? 'Allow health records?' : 'Withdraw consent?',
      message: on
          ? 'We store the health records and documents you add. They stay private until you share them.'
          : 'Your records will be hidden from other owners and pending reviews cancelled. Records stay saved until you delete them.',
      confirmLabel: on ? 'I consent' : 'Withdraw',
      destructive: !on,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final failure = await (on
        ? session.grantHealthConsent()
        : session.withdrawHealthConsent());
    if (mounted) setState(() => _busy = false);
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } else if (!on) {
      await pets.load();
    }
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: const IconTile(Icons.medical_information_outlined),
    title: const Text('Health records consent'),
    value: widget.granted,
    onChanged: _busy ? null : _set,
  );
}
