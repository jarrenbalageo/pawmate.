import 'package:get_it/get_it.dart';

import 'data/api_pet_repository.dart';
import 'domain/pet_repository.dart';
import 'presentation/bloc/pet_editor_cubit.dart';
import 'presentation/bloc/pets_cubit.dart';

typedef PetEditorArgs = ({String? petId, String? defaultCity, PetStep step});

void registerPetsDependencies(GetIt di) {
  di
    ..registerLazySingleton<PetRepository>(() => ApiPetRepository(di()))
    ..registerLazySingleton(
      () => PetsCubit(di(), di()),
      dispose: (c) => c.close(),
    )
    ..registerFactoryParam<PetEditorCubit, PetEditorArgs, void>(
      (args, _) => PetEditorCubit(
        repository: di(),
        picker: di(),
        onSaved: di<PetsCubit>().upsert,
        petId: args.petId,
        defaultCity: args.defaultCity,
        step: args.step,
      ),
    );
}
