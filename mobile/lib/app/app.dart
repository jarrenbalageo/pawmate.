import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/media/private_image.dart';
import '../features/authentication/presentation/bloc/session_cubit.dart';
import '../features/authentication/presentation/bloc/session_state.dart';
import '../features/matches/presentation/matches_cubit.dart';
import '../features/pets/presentation/bloc/pets_cubit.dart';
import '../features/pets/presentation/widgets/pet_widgets.dart';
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
  late final _session = widget.di<SessionCubit>();
  late final _pets = widget.di<PetsCubit>();
  late final _matches = widget.di<MatchesCubit>();
  late final _images = widget.di<PrivateImageCache>();
  late final GoRouter _router = buildRouter(
    di: widget.di,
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

  static bool _ready(SessionState s) =>
      s is SignedIn &&
      s.user.emailVerified &&
      s.user.pendingConsents.isEmpty &&
      s.user.profile != null;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _session),
      BlocProvider.value(value: _pets),
      BlocProvider.value(value: _matches),
    ],
    child: BlocListener<SessionCubit, SessionState>(
      listenWhen: (a, b) => _ready(a) != _ready(b),
      listener: (_, state) {
        if (_ready(state)) {
          _pets.load();
        } else {
          _pets.reset();
          _matches.reset();
          _images.clear();
        }
      },
      child: PrivateImageScope(
        cache: _images,
        child: MaterialApp.router(
          title: AppBrand.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
          builder: (_, child) => PetsErrorListener(child: child!),
        ),
      ),
    ),
  );
}
