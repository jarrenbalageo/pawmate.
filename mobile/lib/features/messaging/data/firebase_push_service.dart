import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../core/config/firebase_options.dart';
import '../domain/messaging.dart';
import 'api_messaging_repository.dart';

PushService pushServiceForPlatform() {
  if (kIsWeb) return const NoPushService();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => FirebasePushService(platform: 'android'),
    TargetPlatform.iOS => FirebasePushService(platform: 'ios'),
    _ => const NoPushService(),
  };
}

class FirebasePushService implements PushService {
  FirebasePushService({required this.platform});

  @override
  final String platform;

  final _tokens = StreamController<String>.broadcast();
  final _received = StreamController<void>.broadcast();
  final _opened = StreamController<AlertTarget>.broadcast();
  var _subscriptions = <StreamSubscription<Object?>>[];
  var _generation = 0;

  @override
  Stream<String> get tokens => _tokens.stream;
  @override
  Stream<void> get received => _received.stream;
  @override
  Stream<AlertTarget> get opened => _opened.stream;

  @override
  Future<void> start() async {
    stop();
    final generation = _generation;
    bool stale() => generation != _generation;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final fcm = FirebaseMessaging.instance;
      final settings = await fcm.requestPermission();
      if (stale() ||
          settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }
      _subscriptions = [
        fcm.onRegistered.listen(_tokens.add),
        FirebaseMessaging.onMessage.listen((_) => _received.add(null)),
        FirebaseMessaging.onMessageOpenedApp.listen(_open),
      ];
      final initial = await fcm.getInitialMessage();
      if (stale()) return;
      if (initial != null) _open(initial);

      // iOS hands over the APNs token shortly after permission is granted.
      for (var i = 0; platform == 'ios' && i < 10; i++) {
        if (await fcm.getAPNSToken() != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (!stale()) await fcm.register();
    } catch (e, stack) {
      developer.log(
        'Push setup failed: ${e is FirebaseException ? e.code : e.runtimeType}',
        name: 'push',
        stackTrace: stack,
      );
    }
  }

  void _open(RemoteMessage message) {
    if (alertTargetFrom(message.data) case final target?) _opened.add(target);
  }

  @override
  void stop() {
    _generation++;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions = [];
  }
}
