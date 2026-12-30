import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../features/authentication/presentation/bloc/auth_form_cubit.dart';
import '../features/authentication/presentation/bloc/session_cubit.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';
import 'theme/app_theme.dart';

class App extends StatefulWidget {
  const App({
    super.key,
    required this.di,
    this.initialLocation = AppRoutes.gate,
  });

  final GetIt di;
  final String initialLocation;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final SessionCubit _session = widget.di<SessionCubit>();
  late final GoRouter _router = buildRouter(
    config: widget.di<AppConfig>(),
    session: _session,
    createAuthCubit: () => widget.di<AuthFormCubit>(),
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    _session.restore();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _session,
    child: MaterialApp.router(
      title: AppBrand.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    ),
  );
}
