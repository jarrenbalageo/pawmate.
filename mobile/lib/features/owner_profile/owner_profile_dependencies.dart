import 'package:get_it/get_it.dart';

import '../authentication/data/api_auth_repository.dart';
import 'data/api_owner_profile_repository.dart';
import 'domain/owner_profile.dart';
import 'presentation/owner_profile_cubit.dart';

void registerOwnerProfileDependencies(GetIt di) {
  di
    ..registerLazySingleton<OwnerProfileRepository>(
      () => ApiOwnerProfileRepository(
        api: di(),
        publish: di<ApiAuthRepository>().publish,
      ),
    )
    ..registerFactory(() => OwnerProfileCubit(di(), di()));
}
