import 'package:get_it/get_it.dart';

import 'data/api_messaging_repository.dart';
import 'data/firebase_push_service.dart';
import 'domain/messaging.dart';
import 'presentation/chat_cubit.dart';
import 'presentation/inbox_cubit.dart';

void registerMessagingDependencies(GetIt di) {
  di
    ..registerLazySingleton<MessagingRepository>(
      () => ApiMessagingRepository(di()),
    )
    ..registerLazySingleton<PushService>(pushServiceForPlatform)
    ..registerLazySingleton(
      () => InboxCubit(di(), di()),
      dispose: (c) => c.close(),
    )
    ..registerFactoryParam<ChatCubit, String, void>(
      (id, _) => ChatCubit(id, di(), di(), di()),
    );
}
