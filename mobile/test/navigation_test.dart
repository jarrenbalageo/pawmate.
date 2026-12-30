import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pawmate/app/app.dart';
import 'package:pawmate/app/di.dart';
import 'package:pawmate/app/router/app_routes.dart';
import 'package:pawmate/app/router/app_shell.dart';
import 'package:pawmate/core/config/app_config.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/features/authentication/data/unavailable_auth_repository.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/onboarding/presentation/pages/policy_page.dart';

class _MockRepo extends Mock implements AuthRepository {}

Future<void> _pump(
  WidgetTester tester, {
  String at = AppRoutes.welcome,
  bool preview = false,
  AuthRepository? repo,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final di = configureDependencies(
    AppConfig(
      environment: AppEnvironment.development,
      apiBaseUrl: '',
      allowShellPreview: preview,
    ),
    container: GetIt.asNewInstance(),
  );
  if (repo != null) {
    di
      ..unregister<AuthRepository>()
      ..registerSingleton<AuthRepository>(repo);
  }
  addTearDown(di.reset);
  await tester.pumpWidget(App(key: UniqueKey(), di: di, initialLocation: at));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'owner@example.com');
  await tester.enterText(fields.at(1), 'password123');
}

void main() {
  testWidgets('welcome leads to register, login, and reset', (tester) async {
    await _pump(tester);
    expect(find.text('Match with care.'), findsOneWidget);

    await _tap(tester, find.text('Get started'));
    expect(find.text('Create your account'), findsOneWidget);

    await _tap(tester, find.text('I already have an account'));
    expect(find.text('Welcome back'), findsOneWidget);

    await _tap(tester, find.text('Forgot password?'));
    expect(find.text('Reset your password'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('policy links open draft policies', (tester) async {
    await _pump(tester);
    for (final policy in Policy.values) {
      await _tap(tester, find.text(policy.linkLabel));
      expect(find.textContaining('Draft summary'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('register validates, toggles password, and reports no backend', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, at: AppRoutes.register);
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

    await _fill(tester);
    await _tap(tester, find.text('Create account'));
    expect(
      find.text(UnavailableAuthRepository.failure.message),
      findsOneWidget,
    );
  });

  testWidgets('successful registration opens email verification', (
    tester,
  ) async {
    final repo = _MockRepo();
    when(
      () => repo.register(email: 'owner@example.com', password: 'password123'),
    ).thenAnswer((_) async => const Ok(null));
    when(() => repo.resendVerification(email: 'owner@example.com'))
        .thenAnswer((_) async => const Ok(null));

    await _pump(tester, at: AppRoutes.register, repo: repo);
    await _fill(tester);
    await _tap(tester, find.text('Create account'));
    expect(find.text('Check your email'), findsOneWidget);

    await _tap(tester, find.text('Resend email'));
    expect(find.text('We sent a new verification link.'), findsOneWidget);
  });

  testWidgets('server field errors clear when the user edits', (tester) async {
    final repo = _MockRepo();
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Err(
        ValidationFailure('Check the form.', fieldErrors: {'email': 'Unknown'}),
      ),
    );
    await _pump(tester, at: AppRoutes.login, repo: repo);
    await _fill(tester);
    await _tap(tester, find.text('Log in'));
    expect(find.text('Unknown'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'b@example.com');
    await tester.pumpAndSettle();
    expect(find.text('Unknown'), findsNothing);
  });

  testWidgets('shell is closed outside preview', (tester) async {
    await _pump(tester, at: AppRoutes.discover);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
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
  });

  testWidgets('unknown and incomplete links recover', (tester) async {
    await _pump(tester, at: AppRoutes.verifyEmail);
    expect(find.text('Welcome back'), findsOneWidget);
    await _pump(tester, at: AppRoutes.policy('nope'));
    expect(find.text('Get started'), findsOneWidget);
    await _pump(tester, at: '/missing');
    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('screens fit a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final route in [
      AppRoutes.welcome,
      AppRoutes.register,
      AppRoutes.login,
      AppRoutes.forgotPassword,
      AppRoutes.policy('welfare'),
      AppRoutes.discover,
    ]) {
      await _pump(tester, at: route, preview: true, size: const Size(320, 568));
      expect(tester.takeException(), isNull, reason: route);
    }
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
