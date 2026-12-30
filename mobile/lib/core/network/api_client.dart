import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../errors/failure.dart';
import '../errors/result.dart';
import '../storage/token_store.dart';

typedef Json = Map<String, dynamic>;

class ApiClient {
  ApiClient({required String baseUrl, required this._tokens, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 20)
      ..headers['Accept'] = 'application/json';
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStore _tokens;
  final _expired = StreamController<void>.broadcast();

  /// Fires when the server rejects the stored session.
  Stream<void> get sessionExpired => _expired.stream;

  Future<Result<T>> get<T>(String path, T Function(Json data) parse) =>
      _send('GET', path, null, parse);

  Future<Result<T>> post<T>(
    String path,
    T Function(Json data) parse, {
    Json? body,
  }) => _send('POST', path, body, parse);

  Future<Result<T>> _send<T>(
    String method,
    String path,
    Json? body,
    T Function(Json data) parse,
  ) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method),
      );
      final payload = response.data;
      final data = payload is Json ? payload['data'] : null;
      return Ok(parse(data is Json ? data : const {}));
    } on DioException catch (e) {
      return Err(await _mapError(e));
    } catch (e, stack) {
      developer.log(
        '$method $path: unexpected ${e.runtimeType}',
        name: 'api',
        stackTrace: stack,
      );
      return const Err(ServerFailure());
    }
  }

  Future<Failure> _mapError(DioException e) async {
    final response = e.response;
    if (response == null) return const NetworkFailure();

    final payload = response.data;
    final error = payload is Json && payload['error'] is Json
        ? payload['error'] as Json
        : const <String, dynamic>{};
    final code = error['code'] as String?;
    final message = error['message'] as String?;
    final status = response.statusCode ?? 500;

    if (code == 'unauthenticated' || code == 'account_restricted') {
      if (e.requestOptions.headers.containsKey('Authorization')) {
        await _tokens.clear();
        _expired.add(null);
      }
    }

    developer.log(
      '${e.requestOptions.method} ${e.requestOptions.path} -> $status '
      '${code ?? ''} [${error['request_id'] ?? '-'}]',
      name: 'api',
    );

    if (message == null || status >= 500) return const ServerFailure();
    if (status == 401 || status == 403) return UnauthorizedFailure(message);
    final fields = error['fields'];
    return ValidationFailure(
      message,
      code: code,
      fieldErrors: fields is Json
          ? {for (final f in fields.entries) f.key: '${f.value}'}
          : const {},
    );
  }
}
