import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/reduced_motion.dart';
import '../../core/widgets/app_state_views.dart';
import '../../features/authentication/domain/entities/auth_user.dart';
import '../../features/authentication/presentation/bloc/auth_form_cubit.dart';
import '../../features/authentication/presentation/bloc/session_cubit.dart';
import '../../features/authentication/presentation/bloc/session_state.dart';
import '../../features/authentication/presentation/pages/consent_page.dart';
import '../../features/authentication/presentation/pages/credentials_page.dart';
import '../../features/authentication/presentation/pages/forgot_password_page.dart';
import '../../features/authentication/presentation/pages/reset_password_page.dart';
import '../../features/authentication/presentation/pages/session_pages.dart';
import '../../features/authentication/presentation/pages/verify_email_page.dart';
import '../../features/discovery/presentation/candidate_page.dart';
import '../../features/discovery/presentation/discover_page.dart';
import '../../features/discovery/presentation/discovery_cubit.dart';
import '../../features/matches/presentation/matches_page.dart';
import '../../features/messaging/presentation/chat_cubit.dart';
import '../../features/messaging/presentation/chat_page.dart';
import '../../features/messaging/presentation/conversations_page.dart';
import '../../features/onboarding/presentation/pages/policy_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../../features/owner_profile/presentation/owner_profile_cubit.dart';
import '../../features/owner_profile/presentation/owner_profile_form_page.dart';
import '../../features/owner_profile/presentation/profile_page.dart';
import '../../features/owner_profile/presentation/settings_page.dart';
import '../../features/pets/pets_dependencies.dart';
import '../../features/pets/presentation/bloc/pet_editor_cubit.dart';
import '../../features/pets/presentation/pages/health_record_page.dart';
import '../../features/pets/presentation/pages/my_pets_page.dart';
import '../../features/pets/presentation/pages/pet_detail_page.dart';
import '../../features/pets/presentation/pages/pet_editor_page.dart';
import '../../features/safety/presentation/blocked_accounts_page.dart';
import '../theme/app_motion.dart';
import 'app_routes.dart';
import 'app_shell.dart';

bool _within(String path, String root) =>
    path == root || path.startsWith('$root/');

/// Decides where a user may be, given their session stage.
String? guardRoute(SessionState session, String path) {
  final inApp =
      AppTab.values.any((tab) => _within(path, tab.path)) ||
      _within(path, AppRoutes.pets) ||
      _within(path, AppRoutes.candidates) ||
      _within(path, AppRoutes.matchDetails) ||
      _within(path, AppRoutes.chats) ||
      path == AppRoutes.editProfile ||
      path == AppRoutes.settings ||
      path == AppRoutes.blocked;
  final isPolicy = _within(path, AppRoutes.policies);
  final isGuest = _within(path, AppRoutes.welcome);
  const staged = {
    AppRoutes.gate,
    AppRoutes.verifyEmail,
    AppRoutes.consent,
    AppRoutes.setupProfile,
  };
  if (!(inApp || isPolicy || isGuest || staged.contains(path))) {
    return null; // Falls through to the not-found page.
  }

  String? only(String target) => path == target ? null : target;

  switch (session) {
    case SessionLoading() || SessionFailure():
      return only(AppRoutes.gate);
    case _ when isPolicy:
      return null;
    case SignedOut():
      return isGuest ? null : AppRoutes.welcome;
    case SignedIn(:final user):
      if (!user.emailVerified) return only(AppRoutes.verifyEmail);
      if (user.pendingConsents.isNotEmpty) return only(AppRoutes.consent);
      if (user.profile == null) return only(AppRoutes.setupProfile);
      // The setup page leaves on its own once the photo upload finishes.
      return inApp || path == AppRoutes.setupProfile
          ? null
          : AppRoutes.discover;
  }
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter buildRouter({
  required GetIt di,
  String initialLocation = AppRoutes.gate,
}) {
  final session = di<SessionCubit>();

  Widget provide<C extends StateStreamableSource<Object?>>(Widget child) =>
      BlocProvider<C>(create: (_) => di<C>(), child: child);
  Widget withAuth(Widget child) => provide<AuthFormCubit>(child);

  Widget editor({String? petId, String? step}) {
    final state = session.state;
    final PetEditorArgs args = (
      petId: petId,
      defaultCity: state is SignedIn ? state.user.profile?.city : null,
      step: PetStep.parse(step),
    );
    return BlocProvider(
      create: (_) => di<PetEditorCubit>(param1: args)..load(),
      child: const PetEditorPage(),
    );
  }

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: _StreamListenable(session.stream),
    redirect: (_, state) => guardRoute(session.state, state.uri.path),
    errorBuilder: (context, state) => Scaffold(
      body: AppEmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: 'This link may be broken or out of date.',
        actionLabel: 'Go back',
        onAction: () => context.go(AppRoutes.gate),
      ),
    ),
    routes: [
      GoRoute(path: AppRoutes.gate, builder: (_, _) => const SessionGatePage()),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomePage(),
        routes: [
          _route(
            'register',
            (_) =>
                withAuth(const CredentialsPage(mode: CredentialsMode.register)),
          ),
          _route(
            'login',
            (_) => withAuth(const CredentialsPage(mode: CredentialsMode.login)),
            routes: [
              _route(
                'forgot-password',
                (_) => withAuth(const ForgotPasswordPage()),
                routes: [
                  _route(
                    'reset',
                    (state) => withAuth(
                      ResetPasswordPage(email: state.extra! as String),
                    ),
                    redirect: (_, state) =>
                        state.extra is String ? null : AppRoutes.forgotPassword,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      _route(
        '${AppRoutes.policies}/:id',
        (state) =>
            PolicyPage(policy: Policy.fromId(state.pathParameters['id'])!),
        redirect: (_, state) =>
            Policy.fromId(state.pathParameters['id']) == null
            ? AppRoutes.gate
            : null,
      ),
      _route(
        AppRoutes.verifyEmail,
        (_) => withAuth(
          _SignedInBuilder(builder: (u) => VerifyEmailPage(email: u.email)),
        ),
      ),
      _route(
        AppRoutes.consent,
        (_) => withAuth(
          _SignedInBuilder(
            builder: (u) => ConsentPage(consents: u.pendingConsents),
          ),
        ),
      ),
      _route(
        AppRoutes.setupProfile,
        (_) => provide<OwnerProfileCubit>(const OwnerProfileFormPage()),
      ),
      _route(
        AppRoutes.editProfile,
        (_) => provide<OwnerProfileCubit>(
          _SignedInBuilder(
            builder: (u) => OwnerProfileFormPage(initial: u.profile),
          ),
        ),
      ),
      _route(
        AppRoutes.settings,
        (_) => _SignedInBuilder(builder: (u) => SettingsPage(user: u)),
      ),
      _route(
        '${AppRoutes.candidates}/:id',
        (state) => CandidatePage(state.extra! as CandidateArgs, canSwipe: true),
        // Candidate data travels in memory, so a restored link starts over.
        redirect: (_, state) =>
            state.extra is CandidateArgs ? null : AppRoutes.discover,
      ),
      _route(
        '${AppRoutes.matchDetails}/:id',
        (state) => MatchDetailPage(
          matchId: state.pathParameters['id']!,
          fromChat: state.uri.queryParameters['from'] == 'chat',
        ),
      ),
      _route(
        '${AppRoutes.chats}/:id',
        (state) => BlocProvider(
          create: (_) =>
              di<ChatCubit>(param1: state.pathParameters['id']!)..load(),
          child: const ChatPage(),
        ),
      ),
      _route(AppRoutes.blocked, (_) => const BlockedAccountsPage()),
      _route(AppRoutes.newPet, (_) => editor()),
      _route(
        '${AppRoutes.pets}/:id',
        (state) => PetDetailPage(petId: state.pathParameters['id']!),
      ),
      _route(
        '${AppRoutes.pets}/:id/records/:record',
        (state) => HealthRecordPage(
          petId: state.pathParameters['id']!,
          recordId: state.pathParameters['record']!,
        ),
      ),
      _route(
        '${AppRoutes.pets}/:id/edit',
        (state) => editor(
          petId: state.pathParameters['id'],
          step: state.uri.queryParameters['step'],
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (_, _) => switch (tab) {
                    AppTab.discover => provide<DiscoveryCubit>(
                      const DiscoverPage(),
                    ),
                    AppTab.matches => const MatchesPage(),
                    AppTab.myPets => const MyPetsPage(),
                    AppTab.profile => _SignedInBuilder(
                      builder: (u) => ProfilePage(user: u),
                    ),
                    AppTab.messages => const ConversationsPage(),
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

/// Keeps the last user on screen while a page animates out after logout.
class _SignedInBuilder extends StatefulWidget {
  const _SignedInBuilder({required this.builder});

  final Widget Function(AuthUser user) builder;

  @override
  State<_SignedInBuilder> createState() => _SignedInBuilderState();
}

class _SignedInBuilderState extends State<_SignedInBuilder> {
  AuthUser? _user;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;
    if (state case SignedIn(:final user)) _user = user;
    final user = _user;
    return user == null ? const SizedBox.shrink() : widget.builder(user);
  }
}

GoRoute _route(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  routes: routes,
  redirect: redirect,
  pageBuilder: (context, state) {
    final child = build(state);
    // Keep native transitions, including iOS swipe-back, unless motion is reduced.
    if (!context.reduceMotion) {
      return MaterialPage<void>(key: state.pageKey, child: child);
    }
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppMotion.fast,
      reverseTransitionDuration: AppMotion.fast,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  },
);
