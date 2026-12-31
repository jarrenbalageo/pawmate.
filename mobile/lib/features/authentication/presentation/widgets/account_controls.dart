import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_parts.dart';
import '../bloc/session_cubit.dart';

class ExportDataTile extends StatefulWidget {
  const ExportDataTile({super.key, required this.email});
  final String email;

  @override
  State<ExportDataTile> createState() => _ExportDataTileState();
}

class _ExportDataTileState extends State<ExportDataTile> {
  bool _busy = false;

  Future<void> _export() async {
    final session = context.read<SessionCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showAppConfirmDialog(
      context,
      title: 'Email a copy of your data?',
      message:
          'We’ll send a file to ${widget.email}. Photos and documents aren’t included.',
      confirmLabel: 'Send',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final failure = await session.exportData();
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(
      SnackBar(content: Text(failure.summary ?? 'Sent to ${widget.email}.')),
    );
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const IconTile(Icons.mail_outline_rounded),
    title: const Text('Export my data'),
    enabled: !_busy,
    trailing: _busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: 'In progress',
            ),
          )
        : null,
    onTap: _export,
  );
}

class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(foregroundColor: AppColors.dangerText),
    onPressed: () => showAppSheet<void>(
      context,
      title: 'Delete your account?',
      child: _DeleteForm(context.read<SessionCubit>()),
    ),
    child: const Text('Delete account'),
  );
}

class _DeleteForm extends StatefulWidget {
  const _DeleteForm(this.session);
  final SessionCubit session;

  @override
  State<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends State<_DeleteForm> {
  final _password = TextEditingController();
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _password.text.isEmpty) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    final failure = await widget.session.deleteAccount(_password.text);
    if (failure == null) {
      if (mounted) navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Your account was deleted.')),
      );
    } else if (mounted) {
      setState(() {
        _busy = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wrong = switch (_failure) {
      ValidationFailure(code: 'incorrect_password', :final message) => message,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const Text(
          'This permanently deletes your profile, pets, photos, health records, matches, and chats. Safety reports are kept.',
          style: AppTypography.body,
        ),
        AppTextField(
          label: 'Password',
          controller: _password,
          isPassword: true,
          errorText: wrong,
          autofillHints: const [AutofillHints.password],
          onChanged: (_) => setState(() => _failure = null),
          onSubmitted: (_) => _submit(),
        ),
        if (_failure != null && wrong == null) FailureBanner(_failure),
        AppButton(
          label: 'Delete permanently',
          isLoading: _busy,
          onPressed: _password.text.isEmpty ? null : _submit,
        ),
      ],
    );
  }
}
