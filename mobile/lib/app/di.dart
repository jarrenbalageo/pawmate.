import 'package:get_it/get_it.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_store.dart';
import '../features/authentication/auth_dependencies.dart';

GetIt configureDependencies(AppConfig config, {GetIt? container}) {
  final di = container ?? GetIt.instance;
  di
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton(
      () => ApiClient(baseUrl: config.apiBaseUrl, tokens: di()),
    );
  registerAuthDependencies(di);
  return di;
}
