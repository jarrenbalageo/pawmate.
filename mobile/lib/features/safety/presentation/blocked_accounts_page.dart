import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/failure.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/form_parts.dart';
import '../domain/safety.dart';
import 'safety_cubit.dart';

class BlockedAccountsPage extends StatefulWidget {
  const BlockedAccountsPage({super.key});

  @override
  State<BlockedAccountsPage> createState() => _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends State<BlockedAccountsPage> {
  late final _cubit = context.read<SafetyCubit>();

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  Future<void> _run(Future<Failure?> action) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = await action;
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(failure.summary!)));
    }
  }

  Future<void> _unblock(BlockedAccount a) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Unblock ${a.name}?',
      message: 'You may see each other’s pets in Discover again. Ended matches stay ended.',
      confirmLabel: 'Unblock',
    );
    if (ok && mounted) await _run(_cubit.unblock(a.id));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Blocked accounts')),
    body: BlocBuilder<SafetyCubit, SafetyState>(
      builder: (context, state) => switch (state) {
        SafetyState(loadFailure: final f?) => AppErrorState(
          failure: f,
          onRetry: _cubit.load,
        ),
        SafetyState(accounts: null) => const AppLoadingState(),
        SafetyState(accounts: final list?) when list.isEmpty =>
          const AppEmptyState(
            icon: Icons.block_rounded,
            title: 'No blocked accounts',
            message: 'People you block appear here.',
          ),
        SafetyState(accounts: final list?) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: list.length + (state.hasMore ? 1 : 0),
              itemBuilder: (context, i) => i == list.length
                  ? AppButton(
                      label: 'Show more',
                      variant: AppButtonVariant.secondary,
                      isLoading: state.busy,
                      onPressed: () => _run(_cubit.loadMore()),
                    )
                  : ListTile(
                      title: Text(list[i].name),
                      subtitle: Text(
                        'Blocked ${MaterialLocalizations.of(context).formatShortDate(list[i].blockedAt)}',
                      ),
                      trailing: TextButton(
                        onPressed: () => _unblock(list[i]),
                        child: const Text('Unblock'),
                      ),
                    ),
            ),
          ),
        ),
      },
    ),
  );
}
