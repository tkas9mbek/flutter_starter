import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/core/data/stored_token_interceptor.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/interceptor/auth_refresh_interceptor.dart';

void main() {
  const url = 'https://api.test/tasks';

  late String? storedToken;
  late int missingTokenCalls;
  late int logoutCalls;
  late List<Object?> sentHeaders;
  late FakeHttpClientAdapter adapter;
  late StoredTokenInterceptor interceptor;

  setUp(() {
    storedToken = 'old';
    missingTokenCalls = 0;
    logoutCalls = 0;
    sentHeaders = [];
    adapter = FakeHttpClientAdapter((options) async {
      sentHeaders.add(options.headers['Authorization']);

      return options.headers['Authorization'] == 'Bearer old'
          ? jsonBody({}, statusCode: 401)
          : jsonBody({});
    });
    interceptor = StoredTokenInterceptor(
      readToken: () async => storedToken,
      onMissingToken: () => missingTokenCalls++,
    );
  });

  Dio refreshingDio() => fakeDio(
    adapter,
    interceptors: [
      interceptor,
      AuthRefreshInterceptor(
        dio: fakeDio(adapter, interceptors: [interceptor]),
        tryRefreshToken: () async => storedToken = 'new',
        logout: () async => logoutCalls++,
      ),
    ],
  );

  test('a replay after a refresh is signed with the new token', () async {
    final response = await refreshingDio().get<Object?>(url);

    expect(response.statusCode, 200);
    expect(sentHeaders, ['Bearer old', 'Bearer new']);
    expect(logoutCalls, 0);
  });

  test('a header the caller set is kept', () async {
    await fakeDio(adapter, interceptors: [interceptor]).get<Object?>(
      url,
      options: Options(headers: {'Authorization': 'Bearer captured'}),
    );

    expect(sentHeaders, ['Bearer captured']);
  });

  test('without a stored token the request is rejected unsent', () async {
    storedToken = null;

    await expectLater(
      fakeDio(adapter, interceptors: [interceptor]).get<Object?>(url),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<UnauthorizedException>(),
        ),
      ),
    );
    expect(missingTokenCalls, 1);
    expect(sentHeaders, isEmpty);
  });
}
