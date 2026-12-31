import 'dart:async';
import 'dart:developer' as developer;

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';
import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_user_mapper.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this._api, required this._tokens}) {
    _api.sessionExpired.listen((_) => _changes.add(null));
  }

  final ApiClient _api;
  final TokenStore _tokens;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  @override
  Stream<AuthUser?> get sessionChanges => _changes.stream;

  static void _ignore(Json _) {}

  @override
  Future<Result<AuthUser?>> restoreSession() async {
    if (await _tokens.read() == null) return const Ok(null);
    final result = await _api.get('/me', authUserFromJson);
    return switch (result) {
      Err(failure: UnauthorizedFailure()) => const Ok(null),
      _ => result,
    };
  }

  @override
  Future<Result<AuthUser>> register({
    required String email,
    required String password,
  }) => _startSession('/auth/register', email, password);

  @override
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) => _startSession('/auth/login', email, password);

  Future<Result<AuthUser>> _startSession(
    String path,
    String email,
    String password,
  ) async {
    final result = await _api.post(
      path,
      (data) => (
        token: data['token'] as String,
        user: authUserFromJson(data['user'] as Json),
      ),
      body: {'email': email, 'password': password},
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        try {
          await _tokens.write(value.token);
        } catch (e) {
          developer.log('Token storage failed: ${e.runtimeType}', name: 'auth');
          return const Err(
            ServerFailure('We couldn’t save your session on this device.'),
          );
        }
        _changes.add(value.user);
        return Ok(value.user);
    }
  }

  @override
  Future<Result<void>> logout() async {
    // Sign out locally even if the server can't be reached.
    await _api.post('/auth/logout', _ignore);
    await _tokens.clear();
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> exportData() => _api.post('/me/export', _ignore);

  @override
  Future<Result<void>> deleteAccount(String password) async {
    final result = await _api.send<void>(
      'DELETE',
      '/me',
      _ignore,
      body: {'password': password},
    );
    if (result is Ok) {
      await _tokens.clear();
      _changes.add(null);
    }
    return result;
  }

  @override
  Future<Result<void>> requestPasswordReset({required String email}) =>
      _api.post('/auth/forgot-password', _ignore, body: {'email': email});

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _api.post(
    '/auth/reset-password',
    _ignore,
    body: {'email': email, 'code': code, 'password': password},
  );

  @override
  Future<Result<AuthUser>> verifyEmail({required String code}) async =>
      _publish(
        await _api.post(
          '/auth/verify-email',
          authUserFromJson,
          body: {'code': code},
        ),
      );

  @override
  Future<Result<void>> resendVerification() =>
      _api.post('/auth/resend-verification', _ignore);

  @override
  Future<Result<AuthUser>> withdrawConsent(String type) async =>
      _publish(await _api.send('DELETE', '/consents/$type', authUserFromJson));

  @override
  Future<Result<AuthUser>> acceptConsents(List<PendingConsent> consents) async {
    final result = await _api.post(
      '/consents',
      authUserFromJson,
      body: {'consents': consents.map(consentToJson).toList()},
    );
    if (result case Err(failure: ValidationFailure(code: 'policy_outdated'))) {
      _publish(await _api.get('/me', authUserFromJson));
    }
    return _publish(result);
  }

  /// Lets other features apply an updated `/me` payload to the session.
  void publish(AuthUser user) => _changes.add(user);

  Result<AuthUser> _publish(Result<AuthUser> result) {
    if (result case Ok(:final value)) _changes.add(value);
    return result;
  }
}
