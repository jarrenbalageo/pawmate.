import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/auth_validators.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthFormCubit>().requestPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listenWhen: (_, next) => next.succeeded(),
      listener: (context, _) =>
          context.go(AppRoutes.resetPassword, extra: _email.text.trim()),
      builder: (context, state) => AppPage(
        title: 'Reset your password',
        actions: [
          AppButton(
            label: 'Send reset code',
            isLoading: state.isSubmitting,
            onPressed: _submit,
          ),
        ],
        children: [
          Text(
            'Enter the email you signed up with and we’ll send you a reset code.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Form(
            key: _formKey,
            onChanged: context.read<AuthFormCubit>().clearFailure,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: AppTextField(
              label: 'Email',
              controller: _email,
              validator: AuthValidators.email,
              errorText: state.fieldError('email'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _submit(),
            ),
          ),
          AuthFeedback(state: state, inlineFields: const {'email'}),
        ],
      ),
    );
  }
}
