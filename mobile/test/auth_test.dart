import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/features/authentication/data/unavailable_auth_repository.dart';
import 'package:pawmate/features/authentication/domain/auth_validators.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/authentication/domain/usecases/auth_usecases.dart';
import 'package:pawmate/features/authentication/presentation/bloc/auth_form_cubit.dart';
import 'package:pawmate/features/authentication/presentation/bloc/auth_form_state.dart';

class _MockRepo extends Mock implements AuthRepository {}

AuthFormCubit _cubit(AuthRepository repo) => AuthFormCubit(
  register: Register(repo),
  login: Login(repo),
  requestPasswordReset: RequestPasswordReset(repo),
  resendVerification: ResendVerification(repo),
);

void main() {
  test('validators reject bad input and accept good input', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('owner@'), isNotNull);
    expect(AuthValidators.email(' owner@example.com '), isNull);
    expect(AuthValidators.newPassword('short'), isNotNull);
    expect(AuthValidators.newPassword('longenough'), isNull);
    expect(AuthValidators.existingPassword(''), isNotNull);
  });

  group('AuthFormCubit', () {
    late _MockRepo repo;
    late AuthFormCubit cubit;

    setUp(() {
      repo = _MockRepo();
      cubit = _cubit(repo);
    });
    tearDown(() => cubit.close());

    test('trims email and emits success', () async {
      when(() => repo.login(email: 'a@b.co', password: 'pw'))
          .thenAnswer((_) async => const Ok(null));
      final states = expectLater(
        cubit.stream,
        emitsInOrder(const [
          AuthFormState.submitting(),
          AuthFormState.success('a@b.co'),
        ]),
      );
      await cubit.login(' a@b.co ', 'pw');
      await states;
    });

    test('ignores a second submit while one is running', () async {
      final pending = Completer<Result<void>>();
      when(() => repo.requestPasswordReset(email: 'a@b.co'))
          .thenAnswer((_) => pending.future);
      final first = cubit.requestPasswordReset('a@b.co');
      await cubit.requestPasswordReset('a@b.co');
      pending.complete(const Ok(null));
      await first;
      verify(() => repo.requestPasswordReset(email: 'a@b.co')).called(1);
    });

    test('maps unexpected exceptions to a server failure', () async {
      when(() => repo.resendVerification(email: 'a@b.co'))
          .thenThrow(Exception('boom'));
      await cubit.resendVerification('a@b.co');
      expect((cubit.state as AuthFormFailure).failure, isA<ServerFailure>());
      cubit.clearFailure();
      expect(cubit.state, const AuthFormState.idle());
    });

    test('does not emit after closing', () async {
      final pending = Completer<Result<void>>();
      when(() => repo.resendVerification(email: 'a@b.co'))
          .thenAnswer((_) => pending.future);
      final call = cubit.resendVerification('a@b.co');
      await cubit.close();
      pending.complete(const Ok(null));
      await expectLater(call, completes);
    });
  });

  test('the placeholder repository never reports success', () async {
    final cubit = _cubit(const UnavailableAuthRepository());
    await cubit.register('a@b.co', 'password1');
    expect(
      cubit.state,
      const AuthFormState.failure(UnavailableAuthRepository.failure),
    );
    await cubit.close();
  });
}
