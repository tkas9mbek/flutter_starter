import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';
import 'package:starter_toolkit/data/interceptor/cleartext_interceptor.dart';

FakeHttpClientAdapter _okAdapter() =>
    FakeHttpClientAdapter((_) async => jsonBody({'ok': true}));

void main() {
  test('rejects http with a DevelopmentException before the adapter', () async {
    final adapter = _okAdapter();
    final dio = fakeDio(adapter, interceptors: [const CleartextInterceptor()]);

    await expectLater(
      dio.get<Object?>('http://api.test/tasks'),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<DevelopmentException>(),
        ),
      ),
    );
    expect(adapter.requests, isEmpty);
  });

  test('lets https through', () async {
    final adapter = _okAdapter();
    final dio = fakeDio(adapter, interceptors: [const CleartextInterceptor()]);

    final response = await dio.get<Object?>('https://api.test/tasks');

    expect(response.statusCode, 200);
    expect(adapter.requests, hasLength(1));
  });

  test('lets http through to an allowed host', () async {
    final adapter = _okAdapter();
    final dio = fakeDio(
      adapter,
      interceptors: [
        const CleartextInterceptor(allowedHosts: {'localhost'}),
      ],
    );

    final response = await dio.get<Object?>('http://localhost:8080/tasks');

    expect(response.statusCode, 200);
    expect(adapter.requests, hasLength(1));
  });

  test('following error interceptors see the rejection unchanged', () async {
    final seen = <DioException>[];
    final dio = fakeDio(
      _okAdapter(),
      interceptors: [
        const CleartextInterceptor(),
        AppErrorInterceptor(customDioErrorHandler: seen.add),
      ],
    );

    await expectLater(
      dio.get<Object?>('http://api.test/tasks'),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<DevelopmentException>(),
        ),
      ),
    );
    expect(seen, hasLength(1));
  });
}
