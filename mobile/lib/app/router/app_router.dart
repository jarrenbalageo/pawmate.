import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/accessibility/reduced_motion.dart';
import '../../core/config/app_config.dart';
import '../../core/widgets/app_state_views.dart';
import '../../features/authentication/presentation/bloc/auth_form_cubit.dart';
import '../../features/authentication/presentation/pages/credentials_page.dart';
import '../../features/authentication/presentation/pages/forgot_password_page.dart';
import '../../features/authentication/presentation/pages/verify_email_page.dart';
import '../../features/onboarding/presentation/pages/policy_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../theme/app_motion.dart';
import 'app_routes.dart';
import 'app_shell.dart';

GoRouter buildRouter({
  required AppConfig config,
  required AuthFormCubit Function() createAuthCubit,
  String initialLocation = AppRoutes.welcome,
}) {
  Widget withAuth(Widget child) =>
      BlocProvider(create: (_) => createAuthCubit(), child: child);

  return GoRouter(
    initialLocation: initialLocation,
    // TODO(api): replace the preview gate with a session-based guard.
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == '/') return AppRoutes.welcome;
      final inShell = AppTab.values.any(
        (tab) => path == tab.path || path.startsWith('${tab.path}/'),
      );
      return inShell && !config.allowShellPreview ? AppRoutes.welcome : null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: AppEmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: 'This link may be broken or out of date.',
        actionLabel: 'Go to welcome',
        onAction: () => context.go(AppRoutes.welcome),
      ),
    ),
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) =>
            WelcomePage(showShellPreview: config.allowShellPreview),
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
              ),
            ],
          ),
          _route(
            'verify-email',
            (state) => withAuth(VerifyEmailPage(email: state.extra! as String)),
            redirect: (_, state) =>
                state.extra is String ? null : AppRoutes.login,
          ),
          _route(
            'policies/:id',
            (state) =>
                PolicyPage(policy: Policy.fromId(state.pathParameters['id'])!),
            redirect: (_, state) =>
                Policy.fromId(state.pathParameters['id']) == null
                ? AppRoutes.welcome
                : null,
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (_, _) => UnavailableTabPage(tab: tab),
                ),
              ],
            ),
        ],
      ),
    ],
  );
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
