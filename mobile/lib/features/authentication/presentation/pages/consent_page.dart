import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../onboarding/presentation/pages/policy_page.dart';
import '../../domain/entities/auth_user.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/account_controls.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/logout_button.dart';

class ConsentPage extends StatefulWidget {
  const ConsentPage({super.key, required this.consents});

  final List<PendingConsent> consents;

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  // Keyed by type and version, so an updated policy must be accepted again.
  final _accepted = <PendingConsent>{};

  bool get _allAccepted => widget.consents.every(_accepted.contains);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFormCubit, AuthFormState>(
      builder: (context, state) => AppPage(
        title: 'Before you continue',
        actions: [
          AppButton(
            label: 'Accept and continue',
            isLoading: state.isSubmitting,
            onPressed: _allAccepted
                ? () => context.read<AuthFormCubit>().acceptConsents(
                    widget.consents,
                  )
                : null,
          ),
          const LogoutButton(),
          const DeleteAccountButton(),
        ],
        children: [
          Text(
            'Review and accept each policy to use your account.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          for (final consent in widget.consents) ...[
            const SizedBox(height: AppSpacing.md),
            _tile(consent),
          ],
          AuthFeedback(state: state),
        ],
      ),
    );
  }

  Widget _tile(PendingConsent consent) {
    final policy = Policy.fromId(consent.type);
    final title = policy?.title ?? consent.type.replaceAll('_', ' ');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: CheckboxListTile(
              value: _accepted.contains(consent),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.only(left: AppSpacing.xs),
              title: Text('I accept the ${title.toLowerCase()}'),
              onChanged: (checked) => setState(
                () => checked == true
                    ? _accepted.add(consent)
                    : _accepted.remove(consent),
              ),
            ),
          ),
          if (policy != null)
            IconButton(
              tooltip: 'Read $title',
              color: AppColors.primary,
              icon: const Icon(Icons.description_outlined),
              onPressed: () => context.push(AppRoutes.policy(policy.id)),
            ),
        ],
      ),
    );
  }
}
