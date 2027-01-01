import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app/router/app_routes.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/core/widgets/app_state_views.dart';
import 'package:pawmate/features/authentication/domain/entities/auth_user.dart';
import 'package:pawmate/features/matches/domain/pet_match.dart';
import 'package:pawmate/features/messaging/domain/messaging.dart';
import 'package:pawmate/features/pets/domain/pet.dart';
import 'package:pawmate/features/pets/presentation/bloc/pet_editor_cubit.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

/// Fails every read while set.
Failure? outage;

Future<Result<T>> _read<T>(Future<Result<T>> Function() call) async =>
    outage == null ? call() : Err(outage!);

class _Pets extends FakePetRepository {
  _Pets(super.pets);
  @override
  Future<Result<List<Pet>>> list() => _read(super.list);
  @override
  Future<Result<Pet>> get(String id) => _read(() => super.get(id));
}

class _Matches extends FakeMatchRepository {
  _Matches() : super(likedBy: {'c1'}, matches: [testMatch()]);
  @override
  Future<Result<MatchPage>> list(PetMode? mode, int page) =>
      _read(() => super.list(mode, page));
  @override
  Future<Result<PetMatch>> get(String id) => _read(() => super.get(id));
}

class _Messaging extends FakeMessagingRepository {
  _Messaging() {
    receive('m-c1', 'Park on Sunday?');
  }
  @override
  Future<Result<ConversationPage>> conversations(int page) =>
      _read(() => super.conversations(page));
}

final _pet = completePet.copyWith(
  healthRecords: const [
    HealthRecord(
      id: 'r1',
      type: 'vaccination',
      name: 'Rabies',
      source: 'document_uploaded',
      documents: [(id: 'd1', url: '/d1')],
    ),
  ],
);

Future<void> _start(
  WidgetTester tester, {
  AuthUser? user = testUser,
  Size size = const Size(390, 844),
}) => pumpApp(
  tester,
  size: size,
  repo: FakeAuthRepository(user: user?.copyWith(healthConsentGranted: true)),
  pets: _Pets([_pet]),
  discovery: FakeDiscoveryRepository({
    PetMode.playdate: [testCandidate],
  }),
  matches: _Matches(),
  messaging: _Messaging(),
  safety: FakeSafetyRepository()
    ..accounts.add((id: 'b', name: 'Ana', blockedAt: DateTime(2026, 12))),
);

Future<void> _go(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Navigator).first)).go(path);
  await tester.pumpAndSettle();
}

Future<void> _check(WidgetTester tester, String screen) async {
  for (final rule in [
    iOSTapTargetGuideline,
    labeledTapTargetGuideline,
    textContrastGuideline,
  ]) {
    final result = await rule.evaluate(tester);
    expect(result.passed, isTrue, reason: '$screen: ${result.reason}');
  }
}

final _loading = [
  AppRoutes.discover,
  AppRoutes.matches,
  AppRoutes.messages,
  AppRoutes.myPets,
  AppRoutes.match('m-c1'),
  AppRoutes.chat('m-c1'),
  AppRoutes.pet('p1'),
  AppRoutes.record('p1', 'r1'),
  AppRoutes.editPet('p1'),
];

final _screens = [
  ..._loading,
  AppRoutes.profile,
  AppRoutes.editProfile,
  AppRoutes.settings,
  AppRoutes.blocked,
  AppRoutes.newPet,
  for (final s in PetStep.values) AppRoutes.editPet('p1', step: s.name),
];

void main() {
  setUp(() => outage = null);

  testWidgets('signed-out screens meet accessibility guidelines', (t) async {
    final handle = t.ensureSemantics();
    await _start(t, user: null);
    for (final path in [
      AppRoutes.register,
      AppRoutes.login,
      AppRoutes.forgotPassword,
      AppRoutes.policy('terms'),
    ]) {
      await _go(t, path);
      await _check(t, path);
    }
    for (final user in [
      testUser.copyWith(emailVerified: false),
      testUser.copyWith(pendingConsents: testConsents),
      testUser.copyWith(profile: null),
    ]) {
      await _start(t, user: user);
      await _check(t, 'onboarding');
    }
    handle.dispose();
  });

  for (final path in _screens) {
    testWidgets('$path meets accessibility guidelines', (t) async {
      final handle = t.ensureSemantics();
      await _start(t);
      await _go(t, path);
      expect(find.text('Page not found'), findsNothing);
      await _check(t, path);
      handle.dispose();
    });
  }

  testWidgets('discovery overlays meet accessibility guidelines', (t) async {
    final handle = t.ensureSemantics();
    await _start(t);
    await tapOn(t, find.byTooltip('Filters'));
    await _check(t, 'filters');
    await tapOn(t, find.text('Show results'));
    await tapOn(t, find.text('Luna'));
    await _check(t, 'candidate');
    await tapOn(t, find.byTooltip('More options'));
    await tapOn(t, find.text('Report Alex'));
    await _check(t, 'report');
    handle.dispose();
  });

  testWidgets('match moment meets accessibility guidelines', (t) async {
    final handle = t.ensureSemantics();
    await _start(t);
    await tapOn(t, find.text('Like'));
    expect(find.text('Keep discovering'), findsOneWidget);
    await _check(t, 'match moment');
    handle.dispose();
  });

  testWidgets('every screen fits a small phone at 2x text', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _start(t, size: const Size(320, 568));
    for (final path in _screens) {
      await _go(t, path);
      expect(t.takeException(), isNull, reason: path);
    }
  });

  for (final path in _loading) {
    for (final failure in const [NetworkFailure(), ServerFailure()]) {
      testWidgets('$path recovers from ${failure.runtimeType}', (t) async {
        outage = failure;
        await _start(t);
        await _go(t, path);
        expect(find.byType(AppErrorState), findsOneWidget);
        outage = null;
        await tapOn(t, find.text('Try again'));
        expect(find.byType(AppErrorState), findsNothing);
      });
    }
  }
}
