import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/pets/domain/pet.dart';
import 'package:pawmate/features/safety/domain/safety.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

Future<void> menu(WidgetTester tester, String item) async {
  await tapOn(tester, find.byTooltip('More options'));
  await tapOn(tester, find.text(item));
}

Future<void> confirm(WidgetTester tester, String label) =>
    tapOn(tester, find.widgetWithText(FilledButton, label));

void main() {
  late FakeSafetyRepository safety;
  late FakeAuthRepository auth;
  setUp(() {
    safety = FakeSafetyRepository();
    auth = FakeAuthRepository(user: testUser);
  });

  testWidgets('block from Discover, then unblock', (tester) async {
    final results = {
      PetMode.playdate: [testCandidate],
    };
    safety.onBlock = results.clear;
    await pumpApp(
      tester,
      repo: auth,
      safety: safety,
      pets: FakePetRepository([completePet.copyWith(hasLocation: true)]),
      discovery: FakeDiscoveryRepository(results),
    );
    await tapOn(tester, find.text('Luna'));

    await menu(tester, 'Report Alex');
    await tapOn(tester, find.text('Animal abuse or neglect'));
    expect(find.textContaining('immediate danger'), findsOneWidget);
    safety.nextFailure = const NetworkFailure();
    await tapOn(tester, find.text('Send report'));
    expect(find.textContaining('Check your connection'), findsOneWidget);
    await tapOn(tester, find.text('Send report'));
    expect(safety.reports.single.subject, (type: SubjectType.pet, id: 'c1'));
    expect(find.textContaining('Report sent'), findsOneWidget);

    await menu(tester, 'Block Alex');
    await confirm(tester, 'Block');
    expect(safety.blocked, hasLength(1));
    expect(find.text('Luna'), findsNothing);

    await tapOn(tester, find.text('Profile'));
    await tapOn(tester, find.byTooltip('Settings'));
    safety.nextFailure = const NetworkFailure();
    await tapOn(tester, find.text('Blocked accounts'));
    await tapOn(tester, find.text('Try again'));
    expect(find.text('Ana'), findsOneWidget);
    await tapOn(tester, find.text('Unblock'));
    await confirm(tester, 'Unblock');
    expect(find.text('No blocked accounts'), findsOneWidget);
  });

  testWidgets('report a message and block its sender', (tester) async {
    final matches = FakeMatchRepository(matches: [testMatch()]);
    safety.onBlock = matches.matches.clear;
    await pumpApp(
      tester,
      repo: auth,
      safety: safety,
      matches: matches,
      messaging: FakeMessagingRepository()..receive('m-c1', 'Send money'),
    );
    await tapOn(tester, find.text('Messages'));
    await tapOn(tester, find.text('Send money'));
    await tester.longPress(find.text('Send money'));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Report message'));
    await tapOn(tester, find.text('Scam or asking for money'));
    await tapOn(tester, find.text('Also block Alex'));
    await tapOn(tester, find.text('Send report'));

    final r = safety.reports.single;
    expect(r.subject, (type: SubjectType.message, id: 'in0'));
    expect(r.block, isTrue);
    expect(find.text('No messages'), findsOneWidget);
  });

  testWidgets('export data and delete the account', (tester) async {
    await pumpApp(tester, repo: auth, safety: safety);
    await tapOn(tester, find.text('Profile'));
    await tapOn(tester, find.byTooltip('Settings'));
    await tapOn(tester, find.text('Export my data'));
    await confirm(tester, 'Send');
    expect(auth.exports, 1);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Delete account'), 200);
    await tapOn(tester, find.text('Delete account'));
    await enterAll(tester, ['wrong']);
    auth.nextFailure = const ValidationFailure(
      'That password is incorrect.',
      code: 'incorrect_password',
    );
    await tapOn(tester, find.text('Delete permanently'));
    expect(find.text('That password is incorrect.'), findsOneWidget);
    await enterAll(tester, ['right']);
    await tapOn(tester, find.text('Delete permanently'));
    expect(auth.user, isNull);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Delete permanently'), findsNothing);
  });

  testWidgets('report form fits a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    safety.accounts.add((id: 'b', name: 'Ana', blockedAt: DateTime(2026)));
    await pumpApp(
      tester,
      repo: auth,
      safety: safety,
      matches: FakeMatchRepository(matches: [testMatch()]),
      size: const Size(320, 568),
    );
    await tapOn(tester, find.text('Matches'));
    await tapOn(tester, find.text('Luna & Bantay'));
    await menu(tester, 'Report Alex');
    await tapOn(tester, find.text('Also block Alex'));
    await tapOn(tester, find.text('Spam'));
    await tapOn(tester, find.text('Send report'));
    expect(safety.reports.single.subject.type, SubjectType.match);
    expect(tester.takeException(), isNull);
  });
}
