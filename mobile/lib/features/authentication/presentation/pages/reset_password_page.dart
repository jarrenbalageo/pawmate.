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
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/auth_validators.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthFormCubit>().resetPassword(
      widget.email,
      _code.text,
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFormCubit, AuthFormState>(
      builder: (context, state) {
        if (state.succeeded()) {
          return Scaffold(
            body: SafeArea(
              child: AppEmptyState(
                icon: Icons.check_circle_outline_rounded,
                title: 'Password updated',
                message: 'Log in with your new password.',
                actionLabel: 'Go to log in',
                onAction: () => context.go(AppRoutes.login),
              ),
            ),
          );
        }
        return AppPage(
          title: 'Choose a new password',
          actions: [
            AppButton(
              label: 'Update password',
              isLoading: state.isSubmitting,
              onPressed: _submit,
            ),
            AppButton(
              label: 'Request a new code',
              variant: AppButtonVariant.text,
              onPressed: () => context.go(AppRoutes.forgotPassword),
            ),
          ],
          children: [
            Text(
              'If an account uses ${widget.email}, we sent it a 6-digit code.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _formKey,
              onChanged: context.read<AuthFormCubit>().clearFailure,
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: Column(
                spacing: AppSpacing.md,
                children: [
                  AppTextField(
                    label: 'Reset code',
                    controller: _code,
                    validator: AuthValidators.code,
                    errorText: state.fieldError('code'),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.oneTimeCode],
                  ),
                  AppTextField(
                    label: 'New password',
                    controller: _password,
                    isPassword: true,
                    validator: AuthValidators.newPassword,
                    errorText: state.fieldError('password'),
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            AuthFeedback(
              state: state,
              inlineFields: const {'code', 'password'},
            ),
          ],
        );
      },
    );
  }
}
