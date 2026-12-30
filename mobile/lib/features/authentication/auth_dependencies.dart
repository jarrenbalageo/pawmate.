import 'package:get_it/get_it.dart';

import 'data/api_auth_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/bloc/auth_form_cubit.dart';
import 'presentation/bloc/session_cubit.dart';

void registerAuthDependencies(GetIt di) {
  di
    ..registerLazySingleton<AuthRepository>(
      () => ApiAuthRepository(api: di(), tokens: di()),
    )
    ..registerLazySingleton(
      () => SessionCubit(di()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerFactory(() => AuthFormCubit(di()));
}
