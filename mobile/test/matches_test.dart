import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/discovery/presentation/swipe_deck.dart';
import 'package:pawmate/features/matches/domain/pet_match.dart';
import 'package:pawmate/features/pets/domain/pet.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

Future<FakeMatchRepository> open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  final repo = FakeMatchRepository(likedBy: {'c1'});
  await pumpApp(
    tester,
    repo: FakeAuthRepository(user: testUser),
    pets: FakePetRepository([completePet.copyWith(hasLocation: true)]),
    discovery: FakeDiscoveryRepository({
      PetMode.playdate: [
        testCandidate.copyWith(id: 'c2', name: 'Rex'),
        testCandidate,
      ],
    }),
    matches: repo,
    size: size,
  );
  return repo;
}

void main() {
  testWidgets('swipe, match, browse matches, and unmatch', (tester) async {
    final repo = await open(tester);
    await tester.drag(find.byType(SwipeDeck), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(repo.swipes, isEmpty);

    await tester.drag(find.text('Rex'), const Offset(-250, 0));
    await tester.pumpAndSettle();
    expect(repo.swipes['c2'], SwipeAction.pass);

    await tapOn(tester, find.text('Like'));
    expect(find.text('You and Luna’s owner matched!'), findsOneWidget);
    await tapOn(tester, find.text('Keep discovering'));
    await tapOn(tester, find.text('Matches'));
    expect(find.text('Luna & Bantay'), findsOneWidget);

    await tapOn(tester, find.text('Breeding'));
    expect(find.text('No breeding matches yet'), findsOneWidget);
    await tapOn(tester, find.text('All'));

    await tapOn(tester, find.text('Luna & Bantay'));
    expect(find.text('Like'), findsNothing);
    await tapOn(tester, find.byTooltip('More options'));
    await tapOn(tester, find.text('Unmatch'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Unmatch'));
    expect(repo.matches, isEmpty);
    expect(find.text('No matches yet'), findsOneWidget);
  });

  testWidgets('a quick fling commits and a vertical drag does not', (
    tester,
  ) async {
    final repo = await open(tester);
    await tester.drag(find.text('Rex'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(repo.swipes, isEmpty);

    await tester.fling(find.text('Rex'), const Offset(-90, 0), 2000);
    await tester.pumpAndSettle();
    expect(repo.swipes['c2'], SwipeAction.pass);
  });

  testWidgets('failed swipe restores the card; detail actions work', (
    tester,
  ) async {
    final repo = await open(tester);
    repo.nextFailure = const NetworkFailure();
    await tapOn(tester, find.text('Pass'));
    expect(find.text('Rex'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);

    await tapOn(tester, find.text('Rex'));
    await tapOn(tester, find.text('Pass'));
    expect(repo.swipes['c2'], SwipeAction.pass);
    expect(find.text('Rex'), findsNothing);
    expect(find.text('Luna'), findsOneWidget);
  });

  testWidgets('matching fits a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 568));
    await tapOn(tester, find.text('Pass'));
    await tapOn(tester, find.text('Like'));
    await tapOn(tester, find.text('Keep discovering'));
    await tapOn(tester, find.text('Matches'));
    expect(find.text('Luna & Bantay'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
