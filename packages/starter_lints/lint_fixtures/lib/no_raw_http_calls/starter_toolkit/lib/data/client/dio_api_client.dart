import 'package:dio/dio.dart';

// Good: the ApiClient implementation in starter_toolkit/lib/data/client/ owns the raw Dio calls.
class DioApiClient {
  const DioApiClient(this._dio);

  final Dio _dio;

  Future<Response<Object?>> request(String path) => _dio.request(path);
}
