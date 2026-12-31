import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/accessibility/reduced_motion.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/media/private_image.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/form_parts.dart';
import '../../discovery/presentation/candidate_page.dart';
import '../../messaging/presentation/inbox_cubit.dart';
import '../../messaging/presentation/messaging_widgets.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_labels.dart';
import '../../safety/domain/safety.dart';
import '../../safety/presentation/safety_actions.dart';
import '../domain/pet_match.dart';
import 'matches_cubit.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  late final _cubit = context.read<MatchesCubit>();
  bool _visible = false;

  // Tabs stay alive offstage; refresh whenever this one is shown again.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) _cubit.load();
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TabHeader('Matches'),
    body: BlocConsumer<MatchesCubit, MatchesState>(
      listenWhen: (a, b) =>
          b.actionFailure != null && a.actionFailure != b.actionFailure,
      listener: (context, s) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(s.actionFailure.summary!)));
        _cubit.clearActionFailure();
      },
      builder: (context, state) {
        final matches = state.matches;
        final columns = context.largeText ? 1 : 2;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final m in [null, ...PetMode.values])
                        AppChoiceChip(
                          label: m?.label ?? 'All',
                          selected: state.mode == m,
                          onSelected: (_) => _cubit.filter(m),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (state) {
                    MatchesState(loadFailure: final f?) => AppErrorState(
                      failure: f,
                      onRetry: _cubit.load,
                    ),
                    _ when matches == null => const AppLoadingState(),
                    _ when matches.isEmpty && !state.hasMore => AppEmptyState(
                      icon: Icons.handshake_outlined,
                      title: state.mode == null
                          ? 'No matches yet'
                          : 'No ${state.mode!.name} matches yet',
                      message: 'When another owner likes your pet too, you’ll see them here.',
                      actionLabel: 'Go to Discover',
                      onAction: () => context.go(AppRoutes.discover),
                    ),
                    _ => RefreshIndicator(
                      onRefresh: _cubit.load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.smd,
                          AppSpacing.page,
                          AppSpacing.lg,
                        ),
                        itemCount:
                            (matches.length / columns).ceil() +
                            (state.hasMore ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.smd),
                        itemBuilder: (_, i) => i * columns >= matches.length
                            ? AppButton(
                                label: 'Show more',
                                variant: AppButtonVariant.secondary,
                                isLoading: state.busy,
                                onPressed: _cubit.loadMore,
                              )
                            : FadeSlideIn(
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: AppSpacing.smd,
                                    children: [
                                      for (var j = 0; j < columns; j++)
                                        Expanded(
                                          child: switch (matches
                                              .elementAtOrNull(
                                                i * columns + j,
                                              )) {
                                            final m? => _MatchTile(m),
                                            null => const SizedBox.shrink(),
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _MatchTile extends StatelessWidget {
  const _MatchTile(this.match);
  final PetMatch match;

  @override
  Widget build(BuildContext context) {
    final c = match.candidate;
    final unread = context.select(
      (InboxCubit i) => i.state.unread[match.id] ?? 0,
    );
    final date = MaterialLocalizations.of(context)
        .formatShortDate(match.matchedAt);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.match(match.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: AspectRatio(
                aspectRatio: context.largeText ? 16 / 9 : 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PrivateImage(
                      path: c.photos.firstOrNull?.thumbnailUrl,
                      label: 'Photo of ${c.name}',
                      fallback: Icons.pets_outlined,
                    ),
                    if (unread > 0)
                      Positioned(
                        top: AppSpacing.sm,
                        right: AppSpacing.sm,
                        child: UnreadBadge(unread),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.smd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  '${c.name} & ${match.petName}',
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                Text(
                  'Matched $date',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppStatusChip(
                  label: match.mode.label,
                  tone: match.mode.tone,
                  icon: match.mode.icon,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    this.fromChat = false,
  });
  final String matchId;
  final bool fromChat;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late final _cubit = context.read<MatchesCubit>();
  late Future<Result<PetMatch>> _future = _cubit.fetch(widget.matchId);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _future,
    builder: (context, snapshot) => switch (snapshot.data) {
      Ok(value: final m) => CandidatePage(
        (candidate: m.candidate, mode: m.mode, petName: m.petName),
        menu: UnmatchMenu(m),
        action: AppButton(
          label: 'Message',
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: () => widget.fromChat && context.canPop()
              ? context.pop()
              : context.push(AppRoutes.chat(m.id)),
        ),
      ),
      final result => Scaffold(
        appBar: AppBar(),
        body: switch (result) {
          Err(failure: ValidationFailure(code: 'not_found')) => AppEmptyState(
            icon: Icons.handshake_outlined,
            title: 'Match unavailable',
            message: 'This match has ended or the profile is hidden.',
            actionLabel: 'Back to Matches',
            onAction: () => context.go(AppRoutes.matches),
          ),
          Err(:final failure) => AppErrorState(
            failure: failure,
            onRetry: () => setState(() {
              _future = _cubit.fetch(widget.matchId);
            }),
          ),
          _ => const AppLoadingState(),
        },
      ),
    },
  );
}

class UnmatchMenu extends StatelessWidget {
  const UnmatchMenu(this.match, {super.key, this.returnTo = AppRoutes.matches});
  final PetMatch match;
  final String returnTo;

  @override
  Widget build(BuildContext context) => SafetyMenu(
    subject: (type: SubjectType.match, id: match.id),
    ownerName: match.candidate.ownerName,
    onBlocked: leaveAfterBlock(context, match.id, returnTo),
    extra: [
      PopupMenuItem(
        onTap: () => _unmatch(context),
        child: const Text('Unmatch'),
      ),
    ],
  );

  static VoidCallback leaveAfterBlock(
    BuildContext context,
    String matchId,
    String returnTo,
  ) {
    final inbox = context.read<InboxCubit>();
    final router = GoRouter.of(context);
    return () {
      inbox.removed(matchId);
      router.go(returnTo);
    };
  }

  Future<void> _unmatch(BuildContext context) async {
    final m = match;
    final cubit = context.read<MatchesCubit>();
    final inbox = context.read<InboxCubit>();
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showAppConfirmDialog(
      context,
      title: 'Unmatch ${m.candidate.name}?',
      message:
          'This ends the match and closes the chat for both of you, and ${m.candidate.name} won’t appear again for ${m.petName} in ${m.mode.label}.',
      confirmLabel: 'Unmatch',
      destructive: true,
    );
    if (!ok) return;
    switch (await cubit.unmatch(m.id)) {
      case Ok():
        inbox.removed(m.id);
        router.go(returnTo);
      case Err(:final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.summary!)));
    }
  }
}
