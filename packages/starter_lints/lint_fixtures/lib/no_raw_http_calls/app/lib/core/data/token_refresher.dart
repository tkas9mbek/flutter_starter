import 'package:dio/dio.dart';

// Good: the app's lib/core/data/ wires Dio itself.
class TokenRefresher {
  const TokenRefresher(this._dio);

  final Dio _dio;

  Future<void> refresh() => _dio.post<void>('/refresh');
}
