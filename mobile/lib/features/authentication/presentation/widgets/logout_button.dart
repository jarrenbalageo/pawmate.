import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/app_button.dart';
import '../bloc/session_cubit.dart';

class LogoutButton extends StatefulWidget {
  const LogoutButton({super.key});

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  bool _busy = false;

  Future<void> _logout() async {
    setState(() => _busy = true);
    await context.read<SessionCubit>().logout();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: 'Log out',
    variant: AppButtonVariant.text,
    isLoading: _busy,
    onPressed: _logout,
  );
}
