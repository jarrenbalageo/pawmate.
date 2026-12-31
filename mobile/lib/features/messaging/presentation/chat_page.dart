import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../matches/domain/pet_match.dart';
import '../../matches/presentation/matches_page.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
import '../../safety/domain/safety.dart';
import '../../safety/presentation/safety_actions.dart';
import '../domain/messaging.dart';
import 'chat_cubit.dart';
import 'messaging_widgets.dart';

String _safetyTip(PetMode mode) => switch (mode) {
  PetMode.breeding => 'Talk to a veterinarian before any breeding decision. Never send money to someone you haven’t met.',
  PetMode.playdate =>
    'Meet somewhere public and supervise play. Keep your home address private.',
  PetMode.companion => 'Introduce pets gradually in a public place. Keep your home address private.',
};

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final _cubit = context.read<ChatCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _cubit.setPaused(true),
      onResume: () => _cubit.setPaused(false),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ChatCubit, ChatState>(
    listenWhen: (a, b) =>
        b.actionFailure != null && a.actionFailure != b.actionFailure,
    listener: (context, s) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.actionFailure.summary!)));
      _cubit.clearActionFailure();
    },
    builder: (context, state) {
      final match = state.match;
      if (state.closed) {
        return Scaffold(
          appBar: AppBar(),
          body: AppEmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Conversation unavailable',
            message: 'This match has ended or the profile is hidden.',
            actionLabel: 'Back to Messages',
            onAction: () => context.go(AppRoutes.messages),
          ),
        );
      }
      if (match == null) {
        return Scaffold(
          appBar: AppBar(),
          body: switch (state.loadFailure) {
            final f? => AppErrorState(failure: f, onRetry: _cubit.load),
            null => const AppLoadingState(),
          },
        );
      }
      return Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          toolbarHeight: 64,
          title: _Header(match),
          actions: [UnmatchMenu(match, returnTo: AppRoutes.messages)],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                children: [
                  if (state.offline)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: AppBanner(
                        message: 'You’re offline. Reconnecting…',
                        tone: AppTone.warning,
                        icon: Icons.wifi_off_rounded,
                      ),
                    ),
                  Expanded(child: _Messages(state, match)),
                  _Composer(onSend: _cubit.send),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header(this.match);
  final PetMatch match;

  @override
  Widget build(BuildContext context) {
    final c = match.candidate;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.input),
        onTap: () => context.push(AppRoutes.match(match.id, fromChat: true)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            spacing: 12,
            children: [
              PetAvatar(c, size: 44, ring: match.mode.style.tint),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h3,
                    ),
                    Text(
                      '${c.ownerName} · ${match.mode.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages(this.state, this.match);
  final ChatState state;
  final PetMatch match;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();
    final messages = state.messages;
    final newestOwn = messages.indexWhere((m) => m.mine && !m.pending);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollUpdateNotification &&
            n.metrics.extentAfter < 200 &&
            (n.scrollDelta ?? 0) > 0) {
          cubit.loadOlder();
        }
        return false;
      },
      child: ListView.builder(
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: messages.length + 1,
        itemBuilder: (context, i) {
          if (i == messages.length) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: state.hasMore
                  ? AppButton(
                      label: 'Show earlier messages',
                      variant: AppButtonVariant.text,
                      isLoading: state.loadingOlder,
                      onPressed: cubit.loadOlder,
                    )
                  : AppBanner(
                      message: _safetyTip(match.mode),
                      tone: match.mode.tone,
                      icon: Icons.shield_outlined,
                    ),
            );
          }
          final m = messages[i];
          final newDay =
              i == messages.length - 1 ||
              !DateUtils.isSameDay(messages[i + 1].sentAt, m.sentAt);
          return Column(
            key: ValueKey(m.clientId ?? m.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (newDay)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    DateUtils.isSameDay(m.sentAt, DateTime.now())
                        ? 'Today'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(m.sentAt),
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondaryStrong,
                    ),
                  ),
                ),
              FadeSlideIn(
                offset: i == 0 ? 12 : 0,
                child: _Bubble(
                  m,
                  sender: match.candidate.ownerName,
                  showStatus: m.pending || i == newestOwn,
                  onReport: () => reportOwner(
                    context,
                    subject: (type: SubjectType.message, id: m.id),
                    ownerName: match.candidate.ownerName,
                    onBlocked: UnmatchMenu.leaveAfterBlock(
                      context,
                      match.id,
                      AppRoutes.messages,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(
    this.message, {
    required this.sender,
    required this.showStatus,
    required this.onReport,
  });
  final VoidCallback onReport;
  final ChatMessage message;
  final String sender;
  final bool showStatus;

  Future<void> _actions(BuildContext context) async {
    final report = await showAppSheet<bool>(
      context,
      title: 'Message from $sender',
      child: Builder(
        builder: (sheet) => Column(
          children: [
            ListTile(
              leading: const IconTile(Icons.copy_rounded),
              title: const Text('Copy'),
              onTap: () => Navigator.of(sheet).pop(false),
            ),
            ListTile(
              leading: const IconTile(
                Icons.flag_outlined,
                tone: AppTone.danger,
              ),
              title: const Text('Report message'),
              onTap: () => Navigator.of(sheet).pop(true),
            ),
          ],
        ),
      ),
    );
    if (report == true) {
      onReport();
    } else if (report == false) {
      await Clipboard.setData(ClipboardData(text: message.body));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();
    final mine = message.mine;
    final failed = message.status == MessageStatus.failed;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(message.sentAt));
    final (label, icon) = switch (message.status) {
      MessageStatus.sending => ('Sending…', Icons.schedule_rounded),
      MessageStatus.failed => ('Not sent', Icons.error_outline_rounded),
      MessageStatus.sent => ('Sent', Icons.check_rounded),
      MessageStatus.read => ('Read', Icons.done_all_rounded),
    };
    final metaColor = failed
        ? AppColors.dangerText
        : AppColors.textSecondaryStrong;
    final meta = [
      if (!message.pending) time,
      if (showStatus) label,
    ].join(' · ');

    final style = AppTypography.body.copyWith(
      color: mine && !failed ? AppColors.surface : AppColors.textPrimary,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          FractionallySizedBox(
            widthFactor: 0.8,
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: Align(
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: Semantics(
                label: mine ? 'You' : sender,
                onLongPressHint: mine ? null : 'Copy or report',
                child: GestureDetector(
                  onLongPress: mine ? null : () => _actions(context),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: failed
                          ? AppColors.dangerSoft
                          : mine
                          ? AppColors.primary
                          : AppColors.surface,
                      border: mine && !failed
                          ? null
                          : Border.all(
                              color: failed
                                  ? AppColors.danger
                                  : AppColors.hairline,
                            ),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(AppRadius.tile),
                        topRight: const Radius.circular(AppRadius.tile),
                        bottomLeft: Radius.circular(mine ? AppRadius.tile : 6),
                        bottomRight: Radius.circular(mine ? 6 : AppRadius.tile),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: mine
                          ? SelectableText(message.body, style: style)
                          : Text(message.body, style: style),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              if (showStatus) Icon(icon, size: 14, color: metaColor),
              Flexible(
                child: Text(
                  meta,
                  style: AppTypography.caption.copyWith(color: metaColor),
                ),
              ),
            ],
          ),
          if (failed)
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: () => cubit.discard(message),
                  child: const Text('Delete'),
                ),
                TextButton(
                  onPressed: () => cubit.retry(message),
                  child: const Text('Retry'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer({required this.onSend});
  final ValueChanged<String> onSend;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    widget.onSend(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.smd,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxMessageLength),
            ],
            decoration: InputDecoration(
              hintText: 'Message',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                borderSide: const BorderSide(color: AppColors.controlBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (_, value, _) => IconButton.filled(
            tooltip: 'Send',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
              disabledBackgroundColor: AppColors.surfaceMuted,
              disabledForegroundColor: AppColors.textSecondaryStrong,
              minimumSize: const Size.square(AppSpacing.minTouchTarget),
            ),
            onPressed: value.text.trim().isEmpty ? null : _send,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
        ),
      ],
    ),
  );
}
