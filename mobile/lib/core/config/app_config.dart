import 'package:flutter/foundation.dart';

abstract final class AppBrand {
  static const name = 'Pawmate';
  static const tagline = 'Match with care.';
}

enum AppEnvironment { development, staging, production }

class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  /// Values come from `--dart-define=APP_ENV=... --dart-define=API_BASE_URL=...`.
  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'development');
    return AppConfig(
      environment: AppEnvironment.values.byName(env),
      apiBaseUrl: const bool.hasEnvironment('API_BASE_URL')
          ? const String.fromEnvironment('API_BASE_URL')
          : _localApi,
    );
  }

  // The Android emulator reaches the host machine at 10.0.2.2.
  static String get _localApi {
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:8000/api/v1';
  }

  final AppEnvironment environment;
  final String apiBaseUrl;
}
