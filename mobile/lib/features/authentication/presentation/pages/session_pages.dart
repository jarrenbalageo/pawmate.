import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_state_views.dart';
import '../bloc/session_cubit.dart';
import '../bloc/session_state.dart';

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
