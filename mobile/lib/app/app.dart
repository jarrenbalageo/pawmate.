import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/media/private_image.dart';
import '../features/authentication/presentation/bloc/session_cubit.dart';
import '../features/authentication/presentation/bloc/session_state.dart';
import '../features/matches/presentation/matches_cubit.dart';
import '../features/messaging/domain/messaging.dart';
import '../features/messaging/presentation/inbox_cubit.dart';
import '../features/messaging/presentation/messaging_widgets.dart';
import '../features/pets/presentation/bloc/pets_cubit.dart';
import '../features/pets/presentation/widgets/pet_widgets.dart';
import '../features/safety/presentation/safety_cubit.dart';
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
  late final _inbox = widget.di<InboxCubit>();
  late final _safety = widget.di<SafetyCubit>();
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
    _inbox.pause();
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
      BlocProvider.value(value: _inbox),
      BlocProvider.value(value: _safety),
    ],
    child: BlocListener<SessionCubit, SessionState>(
      listenWhen: (a, b) => _ready(a) != _ready(b),
      listener: (_, state) {
        if (_ready(state)) {
          _pets.load();
          _inbox.start();
        } else {
          _pets.reset();
          _matches.reset();
          _inbox.reset();
          _safety.reset();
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
          builder: (_, child) => BlocListener<InboxCubit, InboxState>(
            listenWhen: (a, b) => a.alert != b.alert && b.alert != null,
            listener: (_, s) {
              switch (s.alert!.target.kind) {
                case AlertKind.newMatch when _matches.state.matches != null:
                  _matches.load();
                case AlertKind.reviewDecided when _pets.state.pets != null:
                  _pets.load();
                default:
              }
            },
            child: ActivityHost(
              onOpen: (target) => _router.push(alertRoute(target)),
              child: BlocListener<SafetyCubit, SafetyState>(
                listenWhen: (a, b) => b.revision > a.revision,
                listener: (_, _) {
                  if (_matches.state.matches != null) _matches.load();
                  _inbox.refresh();
                  if (_inbox.state.conversations != null) {
                    _inbox.load(quiet: true);
                  }
                },
                child: PetsErrorListener(child: child!),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
