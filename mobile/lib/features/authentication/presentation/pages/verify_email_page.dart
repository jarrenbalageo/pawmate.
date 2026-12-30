import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/auth_validators.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/logout_button.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthFormCubit>().verifyEmail(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthFormCubit, AuthFormState>(
      builder: (context, state) {
        final cubit = context.read<AuthFormCubit>();
        return AppPage(
          title: 'Check your email',
          actions: [
            AppButton(
              label: 'Verify email',
              isLoading: state.isRunning(AuthAction.submit),
              onPressed: state.isSubmitting ? null : _submit,
            ),
            AppButton(
              label: 'Resend code',
              variant: AppButtonVariant.secondary,
              isLoading: state.isRunning(AuthAction.resend),
              onPressed: state.isSubmitting ? null : cubit.resendVerification,
            ),
            const LogoutButton(),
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
              'Enter the 6-digit code we sent to ${widget.email}.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _formKey,
              onChanged: cubit.clearFailure,
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: AppTextField(
                label: 'Verification code',
                controller: _code,
                validator: AuthValidators.code,
                errorText: state.fieldError('code'),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                onSubmitted: (_) => _submit(),
              ),
            ),
            AuthFeedback(
              state: state,
              inlineFields: const {'code'},
              successMessage: state.succeeded(AuthAction.resend)
                  ? 'We sent a new code.'
                  : null,
            ),
          ],
        );
      },
    );
  }
}
