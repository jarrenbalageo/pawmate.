import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app/app.dart';
import 'package:pawmate/app/di.dart';
import 'package:pawmate/app/router/app_router.dart';
import 'package:pawmate/app/router/app_routes.dart';
import 'package:pawmate/app/router/app_shell.dart';
import 'package:pawmate/core/config/app_config.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/authentication/presentation/bloc/session_state.dart';
import 'package:pawmate/features/onboarding/presentation/pages/policy_page.dart';

import 'fake_auth_repository.dart';

Future<FakeAuthRepository> _pump(
  WidgetTester tester, {
  FakeAuthRepository? repo,
  bool preview = false,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = repo ?? FakeAuthRepository();
  final di = configureDependencies(
    AppConfig(
      environment: AppEnvironment.development,
      apiBaseUrl: '',
      allowShellPreview: preview,
    ),
    container: GetIt.asNewInstance(),
  );
  await di.unregister<AuthRepository>();
  di.registerSingleton<AuthRepository>(auth);
  addTearDown(di.reset);
  await tester.pumpWidget(App(key: UniqueKey(), di: di));
  await tester.pumpAndSettle();
  return auth;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, List<String> values) async {
  for (final (i, value) in values.indexed) {
    await tester.enterText(find.byType(TextFormField).at(i), value);
  }
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

void main() {
  test('route guard enforces each session stage', () {
    String? guard(SessionState s, String path, {bool preview = false}) =>
        guardRoute(s, path, preview: preview);
    const out = SessionState.signedOut();
    const ready = SessionState.signedIn(testUser);

    expect(guard(const SessionState.loading(), '/welcome'), AppRoutes.gate);
    expect(guard(out, AppRoutes.discover), AppRoutes.welcome);
    expect(guard(out, AppRoutes.discover, preview: true), isNull);
    expect(guard(out, AppRoutes.consent), AppRoutes.welcome);
    expect(guard(out, '/missing'), isNull);
    expect(guard(ready, AppRoutes.login), AppRoutes.accountReady);
    expect(guard(ready, AppRoutes.policy('terms')), isNull);
    expect(
      guard(
        SessionState.signedIn(testUser.copyWith(emailVerified: false)),
        AppRoutes.accountReady,
      ),
      AppRoutes.verifyEmail,
    );
    expect(
      guard(
        SessionState.signedIn(testUser.copyWith(pendingConsents: testConsents)),
        AppRoutes.discover,
      ),
      AppRoutes.consent,
    );
  });

  testWidgets('policy links open draft policies', (tester) async {
    await _pump(tester);
    expect(find.text('Match with care.'), findsOneWidget);
    for (final policy in Policy.welcomeLinks) {
      await _tap(tester, find.text(policy.linkLabel));
      expect(find.textContaining('Draft summary'), findsOneWidget);
      await _back(tester);
    }
  });

  testWidgets('register validates and toggles password', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    await _tap(tester, find.text('Get started'));
    for (final (i, label) in ['Email', 'Password'].indexed) {
      final node = tester.getSemantics(find.byType(EditableText).at(i));
      expect(node.getSemanticsData().label, contains(label));
    }
    semantics.dispose();

    await _tap(tester, find.text('Create account'));
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Create a password.'), findsOneWidget);

    await _tap(tester, find.byTooltip('Show password'));
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('full sign-up flow through logout', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('Get started'));
    await _enter(tester, ['owner@example.com', 'password123']);
    await _tap(tester, find.text('Create account'));
    expect(find.text('Check your email'), findsOneWidget);

    await _tap(tester, find.text('Resend code'));
    expect(find.text('We sent a new code.'), findsOneWidget);

    await _enter(tester, ['123456']);
    await _tap(tester, find.text('Verify email'));
    expect(find.text('Before you continue'), findsOneWidget);

    final accept = find.widgetWithText(FilledButton, 'Accept and continue');
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);

    for (var i = 0; i < testConsents.length; i++) {
      await _tap(tester, find.byType(Checkbox).at(i));
    }
    // Reading a policy keeps the boxes already ticked.
    await _tap(tester, find.byTooltip('Read Terms of use'));
    await _back(tester);
    await _tap(tester, accept);
    expect(find.text('Your account is ready'), findsOneWidget);

    await _tap(tester, find.text('Log out'));
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('login shows server errors and clears them on edit', (
    tester,
  ) async {
    final repo = await _pump(tester);
    await _tap(tester, find.text('I already have an account'));
    await _enter(tester, ['owner@example.com', 'password123']);

    repo.nextFailure = const UnauthorizedFailure('Wrong credentials');
    await _tap(tester, find.text('Log in'));
    expect(find.text('Wrong credentials'), findsOneWidget);

    repo.nextFailure = const ValidationFailure(
      'Check the form.',
      fieldErrors: {'email': 'Unknown'},
    );
    await _tap(tester, find.text('Log in'));
    expect(find.text('Unknown'), findsOneWidget);

    await _enter(tester, ['b@example.com']);
    await tester.pumpAndSettle();
    expect(find.text('Unknown'), findsNothing);
  });

  testWidgets('password reset flow returns to login', (tester) async {
    await _pump(tester);
    await _tap(tester, find.text('I already have an account'));
    await _tap(tester, find.text('Forgot password?'));
    await _enter(tester, ['owner@example.com']);
    await _tap(tester, find.text('Send reset code'));
    expect(find.text('Choose a new password'), findsOneWidget);

    await _enter(tester, ['123456', 'newpass123']);
    await _tap(tester, find.text('Update password'));
    expect(find.text('Password updated'), findsOneWidget);

    await _tap(tester, find.text('Go to log in'));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('offline startup can be retried', (tester) async {
    final repo = FakeAuthRepository(user: testUser)
      ..nextFailure = const NetworkFailure();
    await _pump(tester, repo: repo);
    expect(find.text('You’re offline'), findsOneWidget);
    await _tap(tester, find.text('Try again'));
    expect(find.text('Your account is ready'), findsOneWidget);
  });

  testWidgets('preview shell switches between all five tabs', (tester) async {
    await _pump(tester, preview: true);
    await _tap(tester, find.byTooltip('Preview main tabs (debug)'));
    for (final tab in AppTab.values) {
      await _tap(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab.label),
        ),
      );
      expect(find.text('${tab.label} isn’t built yet'), findsOneWidget);
    }
    await _tap(tester, find.text('Leave preview'));
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('screens fit a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const size = Size(320, 568);

    await _pump(tester, preview: true, size: size);
    await _tap(tester, find.byTooltip('Preview main tabs (debug)'));
    await _tap(tester, find.text('Leave preview'));
    await _tap(tester, find.text('Animal welfare'));
    await _back(tester);
    await _tap(tester, find.text('Get started'));
    await _tap(tester, find.text('I already have an account'));
    await _tap(tester, find.text('Forgot password?'));
    await _enter(tester, ['owner@example.com']);
    await _tap(tester, find.text('Send reset code'));

    for (final user in [
      testUser.copyWith(emailVerified: false),
      testUser.copyWith(pendingConsents: testConsents),
      testUser,
    ]) {
      await _pump(
        tester,
        repo: FakeAuthRepository(user: user),
        size: size,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome meets tap target and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
