import 'package:get_it/get_it.dart';

import 'data/api_safety_repository.dart';
import 'domain/safety.dart';
import 'presentation/safety_cubit.dart';

void registerSafetyDependencies(GetIt di) {
  di
    ..registerLazySingleton<SafetyRepository>(() => ApiSafetyRepository(di()))
    ..registerLazySingleton(() => SafetyCubit(di()), dispose: (c) => c.close());
}
