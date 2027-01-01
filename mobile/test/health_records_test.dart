import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/pets/data/pet_mapper.dart';
import 'package:pawmate/features/pets/domain/pet.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

const record = HealthRecord(id: 'r1', type: 'vaccination', name: 'Rabies');

Future<FakePetRepository> open(
  WidgetTester tester,
  HealthRecord r, {
  bool consented = true,
  Size size = const Size(390, 844),
}) async {
  final pets = FakePetRepository([
    completePet.copyWith(healthRecords: [r]),
  ]);
  await pumpApp(
    tester,
    onMyPets: true,
    size: size,
    repo: FakeAuthRepository(
      user: testUser.copyWith(healthConsentGranted: consented),
    ),
    pets: pets,
  );
  await tapOn(tester, find.text('Bantay'));
  await tapOn(tester, find.text('Rabies'));
  return pets;
}

HealthRecord saved(FakePetRepository pets) =>
    pets.pets['p1']!.healthRecords.single;

void main() {
  test('mapper reads documents and reviews', () {
    final r = recordFromJson({
      'id': 'r1',
      'record_type': 'vaccination',
      'name': 'Rabies',
      'source': 'professionally_verified',
      'verification_status': 'verified',
      'documents': [
        {'id': 'd1', 'url': '/d1'},
      ],
      'review': {
        'scope': 's',
        'reason': 'ok',
        'decided_at': '2026-12-01T00:00:00+00:00',
        'expires_at': null,
      },
    });
    expect(r.documents.single.url, '/d1');
    expect(r.review!.reason, 'ok');
    expect(r.canRequestReview, isFalse);
  });

  testWidgets('upload, request, edit, and delete', (tester) async {
    final pets = await open(tester, record);
    expect(find.text('Request verification'), findsNothing);

    pets.nextFailure = const NetworkFailure();
    await tapOn(tester, find.text('Add document photo'));
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tapOn(tester, find.text('Add document photo'));
    expect(find.text('Document uploaded'), findsOneWidget);

    await tapOn(tester, find.bySemanticsLabel('View document 1'));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tapOn(tester, find.byType(CloseButton));

    await tapOn(tester, find.text('Request verification'));
    await tapOn(tester, find.text('Send request'));
    expect(find.text('Verification pending'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Edit record'));
    await tapOn(tester, find.text('Continue'));
    await enterAll(tester, ['Rabies booster']);
    await tapOn(tester, find.text('Save record'));
    expect(saved(pets).name, 'Rabies booster');
    expect(find.text('Request verification'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Remove document 1'));
    await tapOn(tester, find.text('Remove'));
    expect(find.text('Owner provided'), findsOneWidget);

    await tapOn(tester, find.text('Delete record'));
    await tapOn(tester, find.text('Delete'));
    expect(pets.pets['p1']!.healthRecords, isEmpty);
    expect(find.text('Not provided'), findsOneWidget);
  });

  testWidgets('shows the rejection reason and allows another try', (
    tester,
  ) async {
    await open(
      tester,
      record.copyWith(
        source: 'document_uploaded',
        verification: 'rejected',
        documents: [(id: 'd1', url: '/d1')],
        review: (
          scope: null,
          reason: 'Photo is blurry.',
          decidedAt: null,
          expiresAt: null,
        ),
      ),
    );
    expect(find.textContaining('Photo is blurry.'), findsOneWidget);
    expect(find.text('Request again'), findsOneWidget);
  });

  testWidgets('without consent only removal is offered', (tester) async {
    await open(
      tester,
      record.copyWith(documents: [(id: 'd1', url: '/d1')]),
      consented: false,
    );
    expect(find.text('Add document photo'), findsNothing);
    expect(find.text('Request verification'), findsNothing);
    expect(find.byTooltip('Remove document 1'), findsOneWidget);
  });

  testWidgets('consent can be withdrawn from Profile', (tester) async {
    final auth = await pumpApp(
      tester,
      repo: FakeAuthRepository(
        user: testUser.copyWith(healthConsentGranted: true),
      ),
    );
    await tapOn(tester, find.text('Profile'));
    await tapOn(tester, find.byTooltip('Settings'));
    await tapOn(tester, find.text('Health records consent'));
    await tapOn(tester, find.text('Withdraw'));
    expect(auth.user!.healthConsentGranted, isFalse);
    await tapOn(tester, find.text('Health records consent'));
    await tapOn(tester, find.text('I consent'));
    expect(auth.user!.healthConsentGranted, isTrue);
  });

  testWidgets('verified record fits a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      tester,
      record.copyWith(
        source: 'professionally_verified',
        verification: 'verified',
        documents: [(id: 'd1', url: '/d1'), (id: 'd2', url: '/d2')],
        review: (
          scope: null,
          reason: 'ok',
          decidedAt: DateTime(2026, 12),
          expiresAt: DateTime(2027, 12),
        ),
      ),
      size: const Size(320, 568),
    );
    expect(find.textContaining('Valid until'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
