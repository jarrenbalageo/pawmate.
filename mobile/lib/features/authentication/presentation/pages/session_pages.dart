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
import '../bloc/session_cubit.dart';
import '../bloc/session_state.dart';
import '../widgets/logout_button.dart';

class SessionGatePage extends StatelessWidget {
  const SessionGatePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, state) => switch (state) {
          SessionFailure(:final failure) => AppErrorState(
            failure: failure,
            onRetry: context.read<SessionCubit>().restore,
          ),
          _ => const AppLoadingState(),
        },
      ),
    ),
  );
}

// TODO(onboarding): replace with owner profile setup.
class AccountReadyPage extends StatelessWidget {
  const AccountReadyPage({
    super.key,
    required this.email,
    this.showShellPreview = false,
  });

  final String email;
  final bool showShellPreview;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Your account is ready',
    actions: [
      if (showShellPreview)
        AppButton(
          label: 'Preview main tabs (debug)',
          variant: AppButtonVariant.secondary,
          onPressed: () => context.go(AppRoutes.discover),
        ),
      const LogoutButton(),
    ],
    children: [
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppStatusChip(label: 'Email verified', tone: AppTone.success),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(
        'You’re signed in as $email. Profile and pet setup aren’t available '
        'in this early build yet.',
        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}
