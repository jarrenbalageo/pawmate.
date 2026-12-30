import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/auth_validators.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';

enum CredentialsMode { register, login }

class CredentialsPage extends StatefulWidget {
  const CredentialsPage({super.key, required this.mode});

  final CredentialsMode mode;

  @override
  State<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends State<CredentialsPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool get _isRegister => widget.mode == CredentialsMode.register;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final cubit = context.read<AuthFormCubit>();
    _isRegister
        ? cubit.register(_email.text, _password.text)
        : cubit.login(_email.text, _password.text);
  }

  void _onSuccess(BuildContext context, AuthFormState state) {
    if (state case AuthFormSuccess(:final email)) {
      _isRegister
          ? context.go(AppRoutes.verifyEmail, extra: email)
          : context.go(AppRoutes.discover);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listenWhen: (_, next) => next is AuthFormSuccess,
      listener: _onSuccess,
      builder: (context, state) => AppPage(
        title: _isRegister ? 'Create your account' : 'Welcome back',
        actions: [
          AppButton(
            label: _isRegister ? 'Create account' : 'Log in',
            isLoading: state.isSubmitting,
            onPressed: _submit,
          ),
          AppButton(
            label: _isRegister
                ? 'I already have an account'
                : 'Create an account',
            variant: AppButtonVariant.text,
            onPressed: () =>
                context.go(_isRegister ? AppRoutes.login : AppRoutes.register),
          ),
        ],
        children: [
          Form(
            key: _formKey,
            onChanged: context.read<AuthFormCubit>().clearFailure,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: AutofillGroup(
              child: Column(
                children: [
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    validator: AuthValidators.email,
                    errorText: state.fieldError('email'),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Password',
                    controller: _password,
                    isPassword: true,
                    validator: _isRegister
                        ? AuthValidators.newPassword
                        : AuthValidators.existingPassword,
                    errorText: state.fieldError('password'),
                    textInputAction: TextInputAction.done,
                    autofillHints: [
                      _isRegister
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
          ),
          if (!_isRegister)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                label: 'Forgot password?',
                variant: AppButtonVariant.text,
                expand: false,
                onPressed: () => context.go(AppRoutes.forgotPassword),
              ),
            ),
          AuthFeedback(state: state),
        ],
      ),
    );
  }
}
