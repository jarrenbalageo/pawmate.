import 'package:get_it/get_it.dart';

import '../core/config/app_config.dart';
import '../features/authentication/auth_dependencies.dart';

GetIt configureDependencies(AppConfig config, {GetIt? container}) {
  final di = container ?? GetIt.instance;
  di.registerSingleton<AppConfig>(config);
  registerAuthDependencies(di);
  return di;
}
