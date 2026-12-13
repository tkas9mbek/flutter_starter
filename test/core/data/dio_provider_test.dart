import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/data/dio_provider.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

void main() {
  late FakeHttpClientAdapter adapter;
  late List<String> authSeen;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpClientAdapter((_) async => jsonBody({'ok': true}));
    authSeen = [];
    final provider = DioProvider(
      authInterceptor: InterceptorsWrapper(
        onRequest: (options, handler) {
          authSeen.add(options.uri.toString());
          handler.next(options);
        },
      ),
    );
    dio = provider.getDio()..httpClientAdapter = adapter;
  });

  test('rejects http before the auth interceptor and the adapter', () async {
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
    expect(authSeen, isEmpty);
    expect(adapter.requests, isEmpty);
  });

  test('sends https through the whole chain', () async {
    final response = await dio.get<Object?>('https://api.test/tasks');

    expect(response.statusCode, 200);
    expect(authSeen, ['https://api.test/tasks']);
    expect(adapter.requests, hasLength(1));
  });

  test('a replayed request goes through the extra interceptors', () async {
    var calls = 0;
    final replayAdapter = FakeHttpClientAdapter(
      (_) async => jsonBody({'ok': true}, statusCode: ++calls == 1 ? 401 : 200),
    );
    final loggedRequests = <String>[];
    final logger = InterceptorsWrapper(
      onRequest: (options, handler) {
        loggedRequests.add(options.uri.toString());
        handler.next(options);
      },
    );
    final refreshingDio = DioProvider(
      tryRefreshToken: () async {},
    ).getDio(extraInterceptors: [logger])..httpClientAdapter = replayAdapter;

    final response = await refreshingDio.get<Object?>('https://api.test/me');

    expect(response.statusCode, 200);
    expect(replayAdapter.requests, hasLength(2));
    expect(loggedRequests, ['https://api.test/me', 'https://api.test/me']);
  });
}
