import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/core/network/api_client.dart';
import 'package:pawmate/core/storage/token_store.dart';
import 'package:pawmate/features/authentication/data/api_auth_repository.dart';
import 'package:pawmate/features/authentication/domain/auth_validators.dart';
import 'package:pawmate/features/authentication/domain/entities/auth_user.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/authentication/presentation/bloc/auth_form_cubit.dart';
import 'package:pawmate/features/authentication/presentation/bloc/auth_form_state.dart';
import 'package:pawmate/features/authentication/presentation/bloc/session_cubit.dart';
import 'package:pawmate/features/authentication/presentation/bloc/session_state.dart';

import 'fake_auth_repository.dart';

class _MockRepo extends Mock implements AuthRepository {}

class _MemoryTokens implements TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> clear() async => token = null;
}

class _Adapter implements HttpClientAdapter {
  int status = 200;
  Object? body;
  bool offline = false;
  late RequestOptions last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    if (offline) {
      throw DioException.connectionError(requestOptions: options, reason: '');
    }
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _userJson = {
  'id': '1',
  'email': 'owner@example.com',
  'email_verified': true,
  'pending_consents': <Object>[],
  'health_records_consent': {
    'type': 'health_records',
    'version': 'draft-1',
    'granted': false,
  },
  'profile': {
    'display_name': 'Sam',
    'city_or_service_area': 'Cebu City',
    'location_precision': 'city',
    'identity_status': 'not_submitted',
    'photo_url': null,
  },
};

Map<String, Object> _error(String code, [Map<String, String>? fields]) => {
  'error': {'code': code, 'message': 'Nope', 'fields': fields ?? {}},
};

Failure _failure(Result<Object?> r) => (r as Err).failure;

void main() {
  test('validators reject bad input and accept good input', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('owner@'), isNotNull);
    expect(AuthValidators.email(' owner@example.com '), isNull);
    expect(AuthValidators.newPassword('short1'), isNotNull);
    expect(AuthValidators.newPassword('longenough'), isNotNull);
    expect(AuthValidators.newPassword('longenough1'), isNull);
    expect(AuthValidators.existingPassword(''), isNotNull);
    expect(AuthValidators.code('12345'), isNotNull);
    expect(AuthValidators.code('123456'), isNull);
  });

  group('ApiAuthRepository', () {
    late _Adapter adapter;
    late _MemoryTokens tokens;
    late ApiAuthRepository repo;

    setUp(() {
      adapter = _Adapter();
      tokens = _MemoryTokens();
      repo = ApiAuthRepository(
        api: ApiClient(
          baseUrl: 'http://test/api/v1',
          tokens: tokens,
          dio: Dio()..httpClientAdapter = adapter,
        ),
        tokens: tokens,
      );
    });

    test('login stores the token and later requests send it', () async {
      adapter.body = {
        'data': {'token': 't0k', 'user': _userJson},
      };
      final changes = expectLater(repo.sessionChanges, emits(testUser));
      await repo.login(email: 'owner@example.com', password: 'pw');
      await changes;
      expect(tokens.token, 't0k');

      adapter.body = {'data': _userJson};
      expect((await repo.restoreSession() as Ok).value, testUser);
      expect(adapter.last.headers['Authorization'], 'Bearer t0k');
    });

    test('an expired session is cleared', () async {
      tokens.token = 'old';
      adapter
        ..status = 401
        ..body = _error('unauthenticated');
      expect((await repo.restoreSession() as Ok).value, isNull);
      expect(tokens.token, isNull);
    });

    test('being offline keeps the session', () async {
      tokens.token = 't0k';
      adapter.offline = true;
      expect(_failure(await repo.restoreSession()), isA<NetworkFailure>());
      expect(tokens.token, 't0k');
    });

    test('logout clears the token even offline', () async {
      tokens.token = 't0k';
      adapter.offline = true;
      await repo.logout();
      expect(tokens.token, isNull);
    });

    test('maps validation, empty, and malformed responses', () async {
      adapter
        ..status = 422
        ..body = _error('invalid_code', {'code': 'Wrong'});
      final failure = _failure(await repo.verifyEmail(code: '123456'));
      expect((failure as ValidationFailure).fieldErrors, {'code': 'Wrong'});

      adapter
        ..status = 204
        ..body = null;
      expect(await repo.resendVerification(), isA<Ok<void>>());

      adapter
        ..status = 200
        ..body = {'data': <String, Object>{}};
      expect(_failure(await repo.verifyEmail(code: '1')), isA<ServerFailure>());
    });
  });

  group('AuthFormCubit', () {
    late _MockRepo repo;
    late AuthFormCubit cubit;

    setUp(() {
      repo = _MockRepo();
      cubit = AuthFormCubit(repo);
    });
    tearDown(() => cubit.close());

    test('normalizes email and emits success', () async {
      when(() => repo.login(email: 'a@b.co', password: 'pw'))
          .thenAnswer((_) async => const Ok(testUser));
      final states = expectLater(
        cubit.stream,
        emitsInOrder(const [
          AuthFormState.submitting(AuthAction.submit),
          AuthFormState.success(AuthAction.submit),
        ]),
      );
      await cubit.login(' A@b.co ', 'pw');
      await states;
    });

    test('ignores a second submit while one is running', () async {
      final pending = Completer<Result<void>>();
      when(repo.resendVerification).thenAnswer((_) => pending.future);
      final first = cubit.resendVerification();
      await cubit.resendVerification();
      pending.complete(const Ok(null));
      await first;
      verify(repo.resendVerification).called(1);
    });

    test('maps unexpected exceptions to a server failure', () async {
      when(repo.resendVerification).thenThrow(Exception('boom'));
      await cubit.resendVerification();
      expect((cubit.state as AuthFormFailure).failure, isA<ServerFailure>());
      cubit.clearFailure();
      expect(cubit.state, const AuthFormState.idle());
    });

    test('does not emit after closing', () async {
      final pending = Completer<Result<AuthUser>>();
      when(() => repo.verifyEmail(code: '123456'))
          .thenAnswer((_) => pending.future);
      final call = cubit.verifyEmail('123456');
      await cubit.close();
      pending.complete(const Ok(testUser));
      await expectLater(call, completes);
    });
  });

  test('SessionCubit follows the repository', () async {
    final repo = FakeAuthRepository(user: testUser);
    final cubit = SessionCubit(repo);
    await cubit.restore();
    expect(cubit.state, const SessionState.signedIn(testUser));
    await cubit.logout();
    expect(cubit.state, const SessionState.signedOut());
    await cubit.close();
  });
}
