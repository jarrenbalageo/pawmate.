import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/features/pets/data/pet_mapper.dart';
import 'package:pawmate/features/pets/domain/pet.dart';
import 'package:pawmate/features/pets/domain/pet_catalog.dart';
import 'package:pawmate/features/pets/presentation/bloc/pet_editor_cubit.dart';
import 'package:pawmate/features/pets/presentation/bloc/pets_cubit.dart';
import 'package:pawmate/features/pets/presentation/pet_labels.dart';

import 'fake_auth_repository.dart';
import 'test_app.dart';

void main() {
  test('age estimates round-trip and clamp month ends', () {
    final now = DateTime(2026, 3, 31);
    expect(birthDateFromAge(1, now), DateTime(2026, 2, 28));
    final pet = Pet(
      dateOfBirth: birthDateFromAge(30, now),
      ageConfidence: 'estimated',
    );
    expect(pet.ageInMonths(now), 30);
    expect(petAge(pet, now), 'About 2 years');
  });

  test('mapper handles the API shapes', () {
    final catalog = catalogFromJson({
      'species': [
        {
          'id': 1,
          'name': 'Dog',
          'breeds': [
            {'id': 2, 'name': 'Aspin'},
          ],
        },
      ],
      'options': {
        'sex': ['male'],
      },
      'details': {
        'playdate': {
          'play_style': ['gentle'],
          'availability': {
            'multi': ['weekends'],
          },
          'meeting_radius_km': 'int',
          'handling_notes': 'text',
        },
      },
      'max_photos': 6,
    });
    final fields = catalog.details[PetMode.playdate]!;
    expect((fields[1] as ChoiceField).multiple, isTrue);
    expect(fields[2], isA<NumberField>());
    expect(catalog.breedsOf(1).single.name, 'Aspin');

    final json = petToJson(completePet.copyWith(bio: '  '));
    expect(json['breed_name'], isNull);
    expect(json['bio'], isNull);
  });

  group('PetEditorCubit', () {
    late FakePetRepository repo;
    late PetEditorCubit cubit;
    setUp(() async {
      repo = FakePetRepository();
      cubit = PetEditorCubit(
        repository: repo,
        picker: FakePicker(),
        onSaved: (_) {},
      );
      await cubit.load();
    });
    tearDown(() => cubit.close());

    test('requires a name and keeps edits after a failed save', () async {
      await cubit.next();
      expect(cubit.state.failure, isA<ValidationFailure>());
      cubit.edit((p) => p.copyWith(name: 'Mochi'));
      repo.nextFailure = const NetworkFailure();
      await cubit.next();
      expect(cubit.state.step, PetStep.basics);
      expect(cubit.state.draft.name, 'Mochi');
      await cubit.next();
      expect(cubit.state.step, PetStep.breed);
      expect(cubit.state.hasUnsavedChanges, isFalse);
    });

    test('skips mode details when no mode is chosen', () async {
      cubit.edit((p) => p.copyWith(name: 'Mochi'));
      await cubit.goTo(PetStep.modes);
      await cubit.next();
      expect(cubit.state.step, PetStep.review);
      cubit.back();
      expect(cubit.state.step, PetStep.modes);
    });

    test('saves trimmed mode details', () async {
      cubit.edit((p) => p.copyWith(name: 'Mochi'));
      await cubit.save();
      await cubit.toggleMode(PetMode.breeding, true);
      cubit.editDetail(PetMode.breeding, 'family_history', ' none known ');
      expect(cubit.state.hasUnsavedChanges, isTrue);
      await cubit.save();
      expect(repo.pets.values.single.modes.single.details, {
        'family_history': 'none known',
      });
      expect(cubit.state.hasUnsavedChanges, isFalse);
    });
  });

  test('PetsCubit ignores results that arrive after logout', () async {
    final cubit = PetsCubit(FakePetRepository([completePet]));
    final pending = cubit.load();
    cubit.reset();
    await pending;
    expect(cubit.state.pets, isNull);
    await cubit.close();
  });

  testWidgets('creates and activates a pet end to end', (tester) async {
    final pets = FakePetRepository();
    await pumpApp(
      tester,
      onMyPets: true,
      repo: FakeAuthRepository(user: testUser),
      pets: pets,
    );
    Future<void> tap(String text) => tapOn(tester, find.text(text));

    await tap('Add a pet');
    await enterAll(tester, ['Mochi']);
    await tap('Add photo');
    expect(find.text('In review'), findsOneWidget);
    await tap('Continue');

    await tap('Cat');
    await tap('Puspin');
    await tap('Continue');

    await tap('Estimate the age');
    await enterAll(tester, ['3', '0']);
    await tap('Female');
    await tap('Continue');

    await tap('Small');
    await tap('Calm');
    await tap('Low');
    await enterAll(tester, ['Loves naps.']);
    await tap('Continue');

    await tap('Playdate');
    await tap('Continue');

    await tap('Weekends');
    await tap('Continue');

    await tap('I consent to storing health records');
    await tap('Add health record');
    await enterAll(tester, ['Rabies']);
    await tap('Save record');
    expect(find.text('Owner provided'), findsOneWidget);

    await tap('Activate profile');
    expect(find.text('Mochi'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    final pet = pets.pets.values.single;
    expect(pet.city, 'Cebu City');
    expect(pet.modes.single.details, {
      'availability': ['weekends'],
    });
    expect(pet.healthRecords.single.name, 'Rabies');
  });

  testWidgets('pauses one mode, edits, and deletes a pet', (tester) async {
    final pets = FakePetRepository([completePet]);
    await pumpApp(
      tester,
      onMyPets: true,
      repo: FakeAuthRepository(user: testUser),
      pets: pets,
    );

    await tapOn(tester, find.text('Bantay'));
    await tapOn(tester, find.byType(Switch).first);
    expect(pets.pets['p1']!.modes.map((m) => m.isActive), [false, true]);

    pets.nextFailure = const NetworkFailure();
    await tapOn(tester, find.byType(Switch).first);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    await tapOn(tester, find.text('Edit profile'));
    await enterAll(tester, ['Bantay Jr']);
    await tapOn(tester, find.text('Save and exit'));
    expect(find.text('Bantay Jr'), findsOneWidget);

    await tapOn(tester, find.text('Delete profile'));
    await tapOn(tester, find.text('Delete'));
    expect(find.text('Add your first pet'), findsOneWidget);
  });

  testWidgets('list errors can be retried', (tester) async {
    final pets = FakePetRepository([completePet])
      ..nextFailure = const NetworkFailure();
    await pumpApp(
      tester,
      onMyPets: true,
      repo: FakeAuthRepository(user: testUser),
      pets: pets,
    );
    await tapOn(tester, find.text('Try again'));
    expect(find.text('Bantay'), findsOneWidget);
  });

  testWidgets('edits the owner profile', (tester) async {
    final auth = await pumpApp(
      tester,
      onMyPets: true,
      repo: FakeAuthRepository(user: testUser),
    );
    await tapOn(tester, find.text('Profile'));
    await tapOn(tester, find.text('Edit profile'));
    await enterAll(tester, ['Alex']);
    await tapOn(tester, find.text('Approximate distance'));
    await tapOn(tester, find.text('Save changes'));
    expect(find.text('Alex'), findsOneWidget);
    expect(auth.user!.profile!.precision.name, 'approximate');
  });

  testWidgets('pet screens fit a small phone at 2x text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      onMyPets: true,
      repo: FakeAuthRepository(user: testUser),
      pets: FakePetRepository([completePet]),
      size: const Size(320, 568),
    );
    await tapOn(tester, find.text('Bantay'));
    await tapOn(tester, find.text('Edit profile'));
    for (var i = 0; i < PetStep.values.length - 1; i++) {
      await tapOn(tester, find.text('Continue'));
    }
    expect(find.text('Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
