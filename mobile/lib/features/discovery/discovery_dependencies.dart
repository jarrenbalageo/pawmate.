import 'package:get_it/get_it.dart';

import '../pets/presentation/bloc/pets_cubit.dart';
import 'data/api_discovery_repository.dart';
import 'domain/discovery.dart';
import 'presentation/discovery_cubit.dart';

void registerDiscoveryDependencies(GetIt di) {
  di
    ..registerLazySingleton<DiscoveryRepository>(
      () => ApiDiscoveryRepository(di()),
    )
    ..registerLazySingleton<LocationSource>(DeviceLocationSource.new)
    ..registerFactory(
      () => DiscoveryCubit(
        repository: di(),
        pets: di(),
        location: di(),
        onPetSaved: di<PetsCubit>().upsert,
      ),
    );
}
