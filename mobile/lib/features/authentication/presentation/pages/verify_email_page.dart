import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_status.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFormCubit, AuthFormState>(
      builder: (context, state) => AppPage(
        title: 'Check your email',
        actions: [
          AppButton(
            label: 'Continue to log in',
            onPressed: () => context.go(AppRoutes.login),
          ),
          AppButton(
            label: 'Resend email',
            variant: AppButtonVariant.secondary,
            isLoading: state.isSubmitting,
            onPressed: () =>
                context.read<AuthFormCubit>().resendVerification(email),
          ),
        ],
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStatusChip(
              label: 'Verification pending',
              tone: AppTone.warning,
              icon: Icons.schedule_rounded,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'We sent a verification link to $email. Open it to confirm your account.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          AuthFeedback(
            state: state,
            successMessage: 'We sent a new verification link.',
          ),
        ],
      ),
    );
  }
}
