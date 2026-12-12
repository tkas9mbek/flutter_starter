import 'package:dio/dio.dart';

class Cache {
  String? get(String key) => null;
}

class ApiTaskLoader {
  const ApiTaskLoader(this._dio, this._uploadDio, this._cache);

  final Dio _dio;
  final Dio _uploadDio;
  final Cache _cache;

  // expect_lint: no_raw_http_calls
  Future<void> send() => _dio.post<Map<String, dynamic>>('/a');

  // A renamed Dio field is caught by its type.
  // expect_lint: no_raw_http_calls
  Future<void> upload() => _uploadDio.put<void>('/a');

  // expect_lint: no_raw_http_calls
  Future<void> direct() => Dio().get<void>('/a');

  // expect_lint: no_raw_http_calls
  Future<void> replay(RequestOptions options) => _dio.fetch<void>(options);

  // Good: a non-request Dio member and a map-like get on another type.
  void close() => _dio.close();

  String? cached() => _cache.get('a');
}
