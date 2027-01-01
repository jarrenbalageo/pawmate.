import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app/router/app_router.dart';
import 'package:pawmate/app/router/app_routes.dart';
import 'package:pawmate/app/router/app_shell.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/authentication/presentation/bloc/session_state.dart';
import 'package:pawmate/features/onboarding/presentation/pages/policy_page.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

void main() {
  test('route guard enforces each session stage', () {
    const guard = guardRoute;
    const out = SessionState.signedOut();
    const ready = SessionState.signedIn(testUser);

    expect(guard(const SessionState.loading(), '/welcome'), AppRoutes.gate);
    expect(guard(out, AppRoutes.discover), AppRoutes.welcome);
    expect(guard(out, AppRoutes.newPet), AppRoutes.welcome);
    expect(guard(out, AppRoutes.consent), AppRoutes.welcome);
    expect(guard(out, '/missing'), isNull);
    expect(guard(ready, AppRoutes.login), AppRoutes.discover);
    expect(guard(ready, AppRoutes.pet('1')), isNull);
    expect(guard(ready, AppRoutes.policy('terms')), isNull);
    expect(
      guard(SessionState.signedIn(testUser.copyWith(profile: null)), '/'),
      AppRoutes.setupProfile,
    );
    expect(
      guard(
        SessionState.signedIn(testUser.copyWith(emailVerified: false)),
        AppRoutes.myPets,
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
    await pumpApp(tester);
    expect(find.text('Match with care.'), findsOneWidget);
    for (final policy in Policy.welcomeLinks) {
      await tapOn(tester, find.text(policy.linkLabel));
      expect(find.textContaining('Draft summary'), findsOneWidget);
      await goBack(tester);
    }
  });

  testWidgets('register validates and toggles password', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await tapOn(tester, find.text('Get started'));
    for (final (i, label) in ['Email', 'Password'].indexed) {
      final node = tester.getSemantics(find.byType(EditableText).at(i));
      expect(node.getSemanticsData().label, contains(label));
    }
    semantics.dispose();

    await tapOn(tester, find.text('Create account'));
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Create a password.'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Show password'));
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('full sign-up flow through logout', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Get started'));
    await enterAll(tester, ['owner@example.com', 'password123']);
    await tapOn(tester, find.text('Create account'));
    expect(find.text('Check your email'), findsOneWidget);

    await tapOn(tester, find.text('Resend code'));
    expect(find.text('We sent a new code.'), findsOneWidget);

    await enterAll(tester, ['123456']);
    await tapOn(tester, find.text('Verify email'));
    expect(find.text('Before you continue'), findsOneWidget);

    final accept = find.widgetWithText(FilledButton, 'Accept and continue');
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);

    for (var i = 0; i < testConsents.length; i++) {
      await tapOn(tester, find.byType(Checkbox).at(i));
    }
    // Reading a policy keeps the boxes already ticked.
    await tapOn(tester, find.byTooltip('Read Terms of use'));
    await goBack(tester);
    await tapOn(tester, accept);
    expect(find.text('Set up your profile'), findsOneWidget);

    await enterAll(tester, ['Sam', 'Cebu City']);
    await tapOn(tester, find.text('Continue'));
    expect(find.text('Photos and name'), findsOneWidget);

    await tapOn(tester, find.byType(CloseButton));
    expect(find.text('Add your first pet'), findsOneWidget);

    await tapOn(tester, find.text('Profile'));
    await tapOn(tester, find.byTooltip('Settings'));
    await tester.scrollUntilVisible(find.text('Log out'), 200);
    await tapOn(tester, find.text('Log out'));
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('login shows server errors and clears them on edit', (
    tester,
  ) async {
    final repo = await pumpApp(tester);
    await tapOn(tester, find.text('I already have an account'));
    await enterAll(tester, ['owner@example.com', 'password123']);

    repo.nextFailure = const UnauthorizedFailure('Wrong credentials');
    await tapOn(tester, find.text('Log in'));
    expect(find.text('Wrong credentials'), findsOneWidget);

    repo.nextFailure = const ValidationFailure(
      'Check the form.',
      fieldErrors: {'email': 'Unknown'},
    );
    await tapOn(tester, find.text('Log in'));
    expect(find.text('Unknown'), findsOneWidget);

    await enterAll(tester, ['b@example.com']);
    await tester.pumpAndSettle();
    expect(find.text('Unknown'), findsNothing);
  });

  testWidgets('password reset flow returns to login', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('I already have an account'));
    await tapOn(tester, find.text('Forgot password?'));
    await enterAll(tester, ['owner@example.com']);
    await tapOn(tester, find.text('Send reset code'));
    expect(find.text('Choose a new password'), findsOneWidget);

    await enterAll(tester, ['123456', 'newpass123']);
    await tapOn(tester, find.text('Update password'));
    expect(find.text('Password updated'), findsOneWidget);

    await tapOn(tester, find.text('Go to log in'));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('offline startup can be retried', (tester) async {
    final repo = FakeAuthRepository(user: testUser)
      ..nextFailure = const NetworkFailure();
    await pumpApp(tester, repo: repo);
    expect(find.text('You’re offline'), findsOneWidget);
    await tapOn(tester, find.text('Try again'));
    expect(find.text('No active pets'), findsOneWidget);
  });

  testWidgets('shell switches between tabs', (tester) async {
    await pumpApp(tester, repo: FakeAuthRepository(user: testUser));
    Finder tab(AppTab t) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(t.label),
    );
    await tapOn(tester, tab(AppTab.discover));
    expect(find.text('No active pets'), findsOneWidget);
    await tapOn(tester, tab(AppTab.matches));
    expect(find.text('No matches yet'), findsOneWidget);
    await tapOn(tester, tab(AppTab.messages));
    expect(find.text('No messages'), findsOneWidget);
    await tapOn(tester, tab(AppTab.profile));
    expect(find.text('Sam'), findsOneWidget);
  });

  testWidgets('screens fit a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const size = Size(320, 568);

    await pumpApp(tester, size: size);
    await tapOn(tester, find.text('Animal welfare'));
    await goBack(tester);
    await tapOn(tester, find.text('Get started'));
    await tapOn(tester, find.text('I already have an account'));
    await tapOn(tester, find.text('Forgot password?'));
    await enterAll(tester, ['owner@example.com']);
    await tapOn(tester, find.text('Send reset code'));

    for (final user in [
      testUser.copyWith(emailVerified: false),
      testUser.copyWith(pendingConsents: testConsents),
      testUser.copyWith(profile: null),
      testUser,
    ]) {
      await pumpApp(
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
    await pumpApp(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
