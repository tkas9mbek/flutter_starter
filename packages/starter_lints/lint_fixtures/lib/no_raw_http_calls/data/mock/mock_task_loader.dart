import 'package:dio/dio.dart';

// Good: a mock/ twin.
class MockTaskLoader {
  const MockTaskLoader(this._dio);

  final Dio _dio;

  Future<void> load() => _dio.get<void>('/a');
}
