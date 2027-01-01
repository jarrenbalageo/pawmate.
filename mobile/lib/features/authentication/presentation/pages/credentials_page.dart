import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../domain/auth_validators.dart';
import '../bloc/auth_form_cubit.dart';
import '../bloc/auth_form_state.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_pet_backdrop.dart';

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

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final backdropHeight = topInset + 216;
    const sheetOverlap = 28.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocBuilder<AuthFormCubit, AuthFormState>(
        builder: (context, state) => Scaffold(
        backgroundColor: AppColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _heroHeader(context, backdropHeight, sheetOverlap),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSpacing.maxContentWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              AppSpacing.sm,
                              AppSpacing.page,
                              0,
                            ),
                            child: _formBody(context, state),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            AppSpacing.lg,
                            AppSpacing.page,
                            AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.sm,
                            children: [
                              AppButton(
                                label: _isRegister
                                    ? 'Create account'
                                    : 'Log in',
                                isLoading: state.isSubmitting,
                                onPressed: _submit,
                              ),
                              AppButton(
                                label: _isRegister
                                    ? 'I already have an account'
                                    : 'Create an account',
                                variant: AppButtonVariant.text,
                                onPressed: () => context.go(
                                  _isRegister
                                      ? AppRoutes.login
                                      : AppRoutes.register,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  }

  Widget _heroHeader(
    BuildContext context,
    double backdropHeight,
    double sheetOverlap,
  ) {
    final canPop = Navigator.of(context).canPop();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: AuthPetBackdrop(
            isRegister: _isRegister,
            height: backdropHeight,
          ),
        ),
        if (canPop)
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  elevation: 0,
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.primaryDark,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: sheetOverlap + 18,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.deck),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 4,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                  ),
                  child: ExcludeSemantics(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: AppElevation.floating,
                      ),
                      alignment: Alignment.center,
                      child: const BrandMark(size: 34),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _formBody(BuildContext context, AuthFormState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          _isRegister ? 'Create your account' : 'Welcome back',
          style: AppTypography.h1.copyWith(color: AppColors.primaryDark),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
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
      AuthFeedback(state: state, inlineFields: const {'email', 'password'}),
    ],
  );
}
