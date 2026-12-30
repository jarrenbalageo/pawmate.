import 'dart:async';
import 'dart:developer' as developer;
import 'dart:typed_data';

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

  Future<Result<T>> send<T>(
    String method,
    String path,
    T Function(Json data) parse, {
    Json? body,
  }) => _send(method, path, body, parse);

  /// Parses the whole payload, for paginated responses.
  Future<Result<T>> getPage<T>(String path, T Function(Json payload) parse) =>
      _request('GET', path, null, (payload) => parse(payload as Json));

  Future<Result<List<T>>> getList<T>(String path, T Function(Json) parse) =>
      _request(
        'GET',
        path,
        null,
        (payload) => [
          for (final item in ((payload as Json)['data'] as List).cast<Json>())
            parse(item),
        ],
      );

  Future<Result<T>> upload<T>(
    String path,
    Uint8List bytes,
    T Function(Json data) parse,
  ) => _send(
    'POST',
    path,
    FormData.fromMap({
      'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
    }),
    parse,
  );

  Future<Result<Uint8List>> getBytes(String path) => _request(
    'GET',
    path,
    null,
    (payload) => Uint8List.fromList(payload as List<int>),
    responseType: ResponseType.bytes,
  );

  Future<Result<T>> _send<T>(
    String method,
    String path,
    Object? body,
    T Function(Json data) parse,
  ) => _request(method, path, body, (payload) {
    final data = payload is Json ? payload['data'] : null;
    return parse(data is Json ? data : const {});
  });

  Future<Result<T>> _request<T>(
    String method,
    String path,
    Object? body,
    T Function(Object? payload) parse, {
    ResponseType? responseType,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method, responseType: responseType),
      );
      return Ok(parse(response.data));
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
