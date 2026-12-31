import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository) : super(const SessionState.loading()) {
    _subscription = _repository.sessionChanges.listen(
      (user) => emit(_stateFor(user)),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _subscription;
  bool _loggingOut = false;

  Future<void> restore() async {
    emit(const SessionState.loading());
    final result = await _repository.restoreSession();
    if (!isClosed) emit(result.fold(SessionState.failure, _stateFor));
  }

  Future<void> logout() async {
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      await _repository.logout();
    } finally {
      _loggingOut = false;
    }
  }

  /// Returns the failure, if any.
  Future<Failure?> grantHealthConsent() async {
    if (state case SignedIn(user: AuthUser(healthConsent: final consent?))) {
      final result = await _repository.acceptConsents([consent]);
      return result.fold((f) => f, (_) => null);
    }
    return const ServerFailure();
  }

  /// Returns the failure, if any.
  Future<Failure?> withdrawHealthConsent() async {
    final result = await _repository.withdrawConsent('health_records');
    return result.fold((f) => f, (_) => null);
  }

  Future<Failure?> exportData() async =>
      (await _repository.exportData()).fold((f) => f, (_) => null);

  Future<Failure?> deleteAccount(String password) async =>
      (await _repository.deleteAccount(password)).fold((f) => f, (_) => null);

  static SessionState _stateFor(AuthUser? user) => user == null
      ? const SessionState.signedOut()
      : SessionState.signedIn(user);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
