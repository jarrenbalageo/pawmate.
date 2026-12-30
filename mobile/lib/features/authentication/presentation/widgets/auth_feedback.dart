import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_status.dart';
import '../bloc/auth_form_state.dart';

extension AuthFormStateX on AuthFormState {
  bool get isSubmitting => this is AuthFormSubmitting;

  bool isRunning(AuthAction action) => this == AuthFormState.submitting(action);

  bool succeeded([AuthAction action = AuthAction.submit]) =>
      this == AuthFormState.success(action);

  String? fieldError(String field) => switch (this) {
    AuthFormFailure(failure: ValidationFailure(:final fieldErrors)) =>
      fieldErrors[field],
    _ => null,
  };
}

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({
    super.key,
    required this.state,
    this.successMessage,
    this.inlineFields = const {},
  });

  final AuthFormState state;
  final String? successMessage;

  /// Fields that show their own errors, so the banner can stay hidden.
  final Set<String> inlineFields;

  @override
  Widget build(BuildContext context) {
    final banner = switch (state) {
      AuthFormFailure(failure: ValidationFailure(:final fieldErrors))
          when fieldErrors.isNotEmpty &&
              inlineFields.containsAll(fieldErrors.keys) =>
        null,
      AuthFormFailure(:final failure) => AppBanner(
        message: failure.message,
        tone: failure is NetworkFailure ? AppTone.warning : AppTone.danger,
        icon: failure is NetworkFailure ? Icons.wifi_off_rounded : null,
      ),
      AuthFormSuccess() when successMessage != null => AppBanner(
        message: successMessage!,
        tone: AppTone.success,
      ),
      _ => null,
    };
    if (banner == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: banner,
    );
  }
}
