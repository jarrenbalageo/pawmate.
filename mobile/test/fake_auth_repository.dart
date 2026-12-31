import 'dart:async';

import 'package:pawmate/core/errors/failure.dart';
import 'package:pawmate/core/errors/result.dart';
import 'package:pawmate/features/authentication/domain/entities/auth_user.dart';
import 'package:pawmate/features/authentication/domain/repositories/auth_repository.dart';
import 'package:pawmate/features/owner_profile/domain/owner_profile.dart';

const testConsents = [
  PendingConsent(type: 'terms', version: 'draft-1'),
  PendingConsent(type: 'privacy', version: 'draft-1'),
  PendingConsent(type: 'community_rules', version: 'draft-1'),
  PendingConsent(type: 'animal_welfare', version: 'draft-1'),
];

const testProfile = OwnerProfile(displayName: 'Sam', city: 'Cebu City');

const testUser = AuthUser(
  id: '1',
  email: 'owner@example.com',
  emailVerified: true,
  profile: testProfile,
  healthConsent: PendingConsent(type: 'health_records', version: 'draft-1'),
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user});

  AuthUser? user;
  Failure? nextFailure;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  @override
  Stream<AuthUser?> get sessionChanges => _changes.stream;

  Future<Result<T>> _result<T>(T Function() value) async {
    final failure = nextFailure;
    nextFailure = null;
    return failure == null ? Ok(value()) : Err(failure);
  }

  Future<Result<AuthUser>> _set(AuthUser next) => _result(() {
    user = next;
    _changes.add(next);
    return next;
  });

  @override
  Future<Result<AuthUser?>> restoreSession() => _result(() => user);

  @override
  Future<Result<AuthUser>> register({
    required String email,
    required String password,
  }) => _set(
    testUser.copyWith(
      email: email,
      emailVerified: false,
      pendingConsents: testConsents,
      profile: null,
    ),
  );

  Future<Result<AuthUser>> update(AuthUser next) => _set(next);

  @override
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) => _set(testUser.copyWith(email: email));

  @override
  Future<Result<void>> logout() async {
    user = null;
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> requestPasswordReset({required String email}) =>
      _result(() {});

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _result(() {});

  @override
  Future<Result<AuthUser>> verifyEmail({required String code}) =>
      _set(user!.copyWith(emailVerified: true));

  var exports = 0;
  @override
  Future<Result<void>> exportData() => _result(() => exports++);

  @override
  Future<Result<void>> deleteAccount(String password) => _result(() {
    user = null;
    _changes.add(null);
  });

  @override
  Future<Result<void>> resendVerification() => _result(() {});

  @override
  Future<Result<AuthUser>> withdrawConsent(String type) =>
      _set(user!.copyWith(healthConsentGranted: false));

  @override
  Future<Result<AuthUser>> acceptConsents(List<PendingConsent> consents) =>
      _set(
        consents.any((c) => c.type == 'health_records')
            ? user!.copyWith(healthConsentGranted: true)
            : user!.copyWith(pendingConsents: []),
      );
}
