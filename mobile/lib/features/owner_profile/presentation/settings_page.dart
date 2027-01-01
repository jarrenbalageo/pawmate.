import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../authentication/domain/entities/auth_user.dart';
import '../../authentication/presentation/bloc/session_cubit.dart';
import '../../authentication/presentation/widgets/account_controls.dart';
import '../../authentication/presentation/widgets/logout_button.dart';
import '../../onboarding/presentation/pages/policy_page.dart';
import '../../pets/presentation/bloc/pets_cubit.dart';
import '../domain/owner_profile.dart';

/// Account, verification, privacy, safety, and legal settings.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final profile = user.profile!;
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

    return AppPage(
      appBarTitle: 'Settings',
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.smd,
            children: [
              Text(
                user.email,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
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
        const SizedBox(height: AppSpacing.md),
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
        const SizedBox(height: AppSpacing.lg),
        const LogoutButton(),
        const SizedBox(height: AppSpacing.xs),
        const DeleteAccountButton(),
      ],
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
    secondary: const IconTile(
      Icons.medical_information_outlined,
      tone: AppTone.brand,
    ),
    title: const Text('Health records consent'),
    activeThumbColor: AppColors.surface,
    value: widget.granted,
    onChanged: _busy ? null : _set,
  );
}
