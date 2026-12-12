import 'package:dio/dio.dart';

// Good: a fake_* file is a twin.
class FakeTaskLoader {
  const FakeTaskLoader(this._dio);

  final Dio _dio;

  Future<void> load() => _dio.get<void>('/a');
}
