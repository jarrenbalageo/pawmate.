import 'package:get_it/get_it.dart';

import 'data/api_match_repository.dart';
import 'domain/pet_match.dart';
import 'presentation/matches_cubit.dart';

void registerMatchesDependencies(GetIt di) {
  di
    ..registerLazySingleton<MatchRepository>(() => ApiMatchRepository(di()))
    ..registerLazySingleton(
      () => MatchesCubit(di()),
      dispose: (c) => c.close(),
    );
}
