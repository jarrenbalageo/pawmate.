import 'package:get_it/get_it.dart';

import '../matches/presentation/matches_cubit.dart';
import '../pets/presentation/bloc/pets_cubit.dart';
import '../safety/presentation/safety_cubit.dart';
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
        matches: di(),
        onMatched: di<MatchesCubit>().added,
        location: di(),
        onPetSaved: di<PetsCubit>().upsert,
        blocksChanged: di<SafetyCubit>().blocksChanged,
      ),
    );
}
