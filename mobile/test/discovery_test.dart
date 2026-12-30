import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/discovery/data/api_discovery_repository.dart';
import 'package:pawmate/features/discovery/domain/discovery.dart';
import 'package:pawmate/features/pets/domain/pet.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

Future<void> openDiscover(
  WidgetTester tester,
  FakeDiscoveryRepository repo, {
  FakePetRepository? pets,
  Size size = const Size(390, 844),
}) async {
  await pumpApp(
    tester,
    repo: FakeAuthRepository(user: testUser),
    pets: pets ?? FakePetRepository([completePet]),
    discovery: repo,
    size: size,
  );
  await tapOn(tester, find.text('Discover'));
}

void main() {
  test('parses a discovery page', () {
    final page = discoveryPageFromJson({
      'current_page': 1,
      'last_page': 2,
      'default_distance_km': 50,
      'preferences': {
        'max_distance_km': null,
        'min_age_months': 12,
        'max_age_months': null,
        'filters': {
          'breed_ids': [3],
          'availability': ['weekends'],
        },
      },
      'data': [
        {
          'id': 'c1',
          'name': 'Luna',
          'species_name': 'Dog',
          'breed_name': 'Beagle',
          'sex': 'female',
          'age_months': null,
          'age_confidence': 'unknown',
          'size_category': 'medium',
          'city_or_service_area': 'Baguio',
          'distance_km': null,
          'temperament_tags': ['calm'],
          'activity_level': 'low',
          'bio': 'Hi',
          'photos': <dynamic>[],
          'details': <String, dynamic>{},
          'health_records': [
            {
              'id': 'r',
              'record_type': 'vaccination',
              'name': 'Rabies',
              'recorded_on': null,
              'source': 'owner_provided',
              'verification_status': 'not_submitted',
            },
          ],
          'owner': {'display_name': 'Alex', 'identity_verified': false},
          'compatibility': {
            'status': 'vet_review',
            'factors': [
              {'label': 'Sex', 'detail': 'x', 'outcome': 'unknown'},
            ],
            'warnings': ['w'],
            'disclaimer': 'd',
          },
        },
      ],
    });
    expect(page.hasMore, isTrue);
    expect(page.filters.breedIds, {3});
    expect(page.filters.activeCount, 3);
    expect(page.candidates.single.fit, FitStatus.vetReview);
  });

  testWidgets('browse, open details, switch mode, filter, locate', (
    tester,
  ) async {
    final repo = FakeDiscoveryRepository({
      PetMode.playdate: [testCandidate],
    });
    await openDiscover(tester, repo);
    expect(find.textContaining('About 5 km away'), findsOneWidget);

    await tapOn(tester, find.text('Luna'));
    expect(find.text('Fit with Bantay'), findsOneWidget);
    expect(find.text('Rabies'), findsOneWidget);
    await goBack(tester);

    await tapOn(tester, find.text('Companion'));
    expect(find.text('No companions yet'), findsOneWidget);
    await tapOn(tester, find.text('Playdate'));

    await tapOn(tester, find.byTooltip('Filters'));
    await tapOn(tester, find.text('1–3 years'));
    await tapOn(tester, find.text('Show results'));
    expect(repo.filters[PetMode.playdate]!.minAgeMonths, 12);
    await tapOn(tester, find.text('Clear filters'));
    expect(find.text('Luna'), findsOneWidget);

    await tapOn(tester, find.text('Use my location to search nearby'));
    expect(repo.located, isNotNull);
    expect(find.text('Use my location to search nearby'), findsNothing);
  });

  testWidgets('offline state retries', (tester) async {
    final repo = FakeDiscoveryRepository({
      PetMode.playdate: [testCandidate],
    })..nextFailure = const NetworkFailure();
    await openDiscover(tester, repo);
    expect(find.text('You’re offline'), findsOneWidget);
    await tapOn(tester, find.text('Try again'));
    expect(find.text('Luna'), findsOneWidget);
  });

  testWidgets('owner can share a health record', (tester) async {
    final pets = FakePetRepository([
      completePet.copyWith(healthRecords: testCandidate.healthRecords),
    ]);
    await pumpApp(
      tester,
      repo: FakeAuthRepository(user: testUser),
      pets: pets,
    );
    await tapOn(tester, find.text('Bantay'));
    await tapOn(tester, find.text('Share in Discover'));
    expect(pets.pets['p1']!.healthRecords.single.shared, isTrue);
  });

  testWidgets('fits a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openDiscover(
      tester,
      FakeDiscoveryRepository({
        PetMode.playdate: [testCandidate],
      }),
      pets: FakePetRepository([
        completePet.copyWith(hasLocation: true),
        completePet.copyWith(id: 'p2', name: 'Second'),
      ]),
      size: const Size(320, 568),
    );
    await tapOn(tester, find.byTooltip('Filters'));
    await tapOn(tester, find.text('Clear filters'));
    await tester.scrollUntilVisible(
      find.text('Luna'),
      200,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    await tapOn(tester, find.text('Luna'));
    expect(tester.takeException(), isNull);
  });
}
