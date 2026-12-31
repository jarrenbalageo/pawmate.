import 'package:get_it/get_it.dart';

import '../core/config/app_config.dart';
import '../core/media/photo_picker.dart';
import '../core/media/private_image.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_store.dart';
import '../features/authentication/auth_dependencies.dart';
import '../features/discovery/discovery_dependencies.dart';
import '../features/matches/matches_dependencies.dart';
import '../features/messaging/messaging_dependencies.dart';
import '../features/owner_profile/owner_profile_dependencies.dart';
import '../features/pets/pets_dependencies.dart';
import '../features/safety/safety_dependencies.dart';

GetIt configureDependencies(AppConfig config, {GetIt? container}) {
  final di = container ?? GetIt.instance;
  di
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton(
      () => ApiClient(baseUrl: config.apiBaseUrl, tokens: di()),
    )
    ..registerLazySingleton(() => PrivateImageCache(di()))
    ..registerLazySingleton<PhotoPicker>(GalleryPhotoPicker.new);
  registerAuthDependencies(di);
  registerOwnerProfileDependencies(di);
  registerPetsDependencies(di);
  registerDiscoveryDependencies(di);
  registerMatchesDependencies(di);
  registerMessagingDependencies(di);
  registerSafetyDependencies(di);
  return di;
}
