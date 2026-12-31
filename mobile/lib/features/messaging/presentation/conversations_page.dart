import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/form_parts.dart';
import '../../pets/presentation/pet_labels.dart';
import '../domain/messaging.dart';
import 'inbox_cubit.dart';
import 'messaging_widgets.dart';

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  late final _cubit = context.read<InboxCubit>();
  bool _visible = false;

  // Tabs stay alive offstage; refresh whenever this one is shown again.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      _cubit.load();
      _cubit.refresh();
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TabHeader('Messages'),
    body: BlocConsumer<InboxCubit, InboxState>(
      listenWhen: (a, b) =>
          b.actionFailure != null && a.actionFailure != b.actionFailure,
      listener: (context, s) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(s.actionFailure.summary!)));
        _cubit.clearActionFailure();
      },
      builder: (context, state) {
        final items = state.conversations;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: switch (state) {
              InboxState(loadFailure: final f?) => AppErrorState(
                failure: f,
                onRetry: _cubit.load,
              ),
              _ when items == null => const AppLoadingState(),
              _ when items.isEmpty && !state.hasMore => AppEmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'No messages',
                message:
                    'Your conversations will appear here after a mutual match.',
                actionLabel: 'Go to Discover',
                onAction: () => context.go(AppRoutes.discover),
              ),
              _ => RefreshIndicator(
                onRefresh: () => Future.wait([_cubit.load(), _cubit.refresh()]),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.smd,
                    AppSpacing.page,
                    AppSpacing.lg,
                  ),
                  itemCount: items.length + (state.hasMore ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.smd),
                  itemBuilder: (_, i) => i == items.length
                      ? AppButton(
                          label: 'Show more',
                          variant: AppButtonVariant.secondary,
                          isLoading: state.busy,
                          onPressed: _cubit.loadMore,
                        )
                      : _ConversationTile(
                          items[i],
                          unread: state.unread[items[i].match.id] ?? 0,
                        ),
                ),
              ),
            },
          ),
        );
      },
    ),
  );
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile(this.conversation, {required this.unread});
  final Conversation conversation;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final m = conversation.match;
    final last = conversation.lastMessage;
    final preview = switch (last) {
      null => 'Say hello',
      ChatMessage(mine: true, :final body) => 'You: $body',
      ChatMessage(:final body) => body,
    };
    return AppCard(
      color: unread > 0 ? AppColors.accentSoft : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.push(AppRoutes.chat(m.id)),
      child: Row(
        spacing: 12,
        children: [
          PetAvatar(m.candidate, size: 60, ring: m.mode.style.tint),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${m.candidate.name} & ${m.petName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Text(
                        preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: unread > 0
                              ? AppColors.textPrimary
                              : AppColors.textSecondaryStrong,
                          fontWeight: unread > 0 ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                    if (unread > 0) UnreadBadge(unread),
                  ],
                ),
                Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(m.mode.icon, size: 14, color: m.mode.style.ink),
                    Flexible(
                      child: Text(
                        [
                          m.mode.label,
                          if (last != null) shortTime(context, last.sentAt),
                        ].join(' · '),
                        style: AppTypography.caption.copyWith(
                          color: m.mode.style.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
