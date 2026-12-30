import 'package:get_it/get_it.dart';

import 'data/unavailable_auth_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'presentation/bloc/auth_form_cubit.dart';

void registerAuthDependencies(GetIt di) {
  di
    ..registerLazySingleton<AuthRepository>(UnavailableAuthRepository.new)
    ..registerLazySingleton(() => Register(di()))
    ..registerLazySingleton(() => Login(di()))
    ..registerLazySingleton(() => RequestPasswordReset(di()))
    ..registerLazySingleton(() => ResendVerification(di()))
    ..registerFactory(
      () => AuthFormCubit(
        register: di(),
        login: di(),
        requestPasswordReset: di(),
        resendVerification: di(),
      ),
    );
}
