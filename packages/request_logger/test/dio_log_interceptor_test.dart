import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/http_bean.dart';
import 'package:request_logger/data/http_log_manager.dart';
import 'package:request_logger/data/request_status.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';

void main() {
  final manager = HttpLogManager.instance;

  Dio buildDio(Future<ResponseBody> Function(RequestOptions) handler) {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio.httpClientAdapter = FakeAdapter(handler);
    dio.interceptors.add(RequestLogger.dioInterceptor());

    return dio;
  }

  setUp(manager.cleanHTTP);

  test('captures a request and its response with timing', () async {
    final dio = buildDio((_) async => FakeAdapter.json({'name': 'John'}));

    await dio.get<dynamic>('/profile', queryParameters: {'page': 1});

    final log = manager.logValues().single;
    expect(log.request?.method, 'GET');
    expect(log.request?.url.path, '/profile');
    expect(log.request?.params, {'page': 1});
    expect(log.response?.statusCode, 200);
    expect(log.response?.data, {'name': 'John'});
    expect(log.response?.duration, isNotNull);
    expect(log.status, RequestStatus.success);
  });

  test(
    'redacts the auth header and token fields in request and response',
    () async {
      final dio = buildDio(
        (_) async => FakeAdapter.json({
          'accessToken': 'response-secret',
          'user': {'refreshToken': 'nested-secret', 'name': 'John'},
        }),
      );

      await dio.post<dynamic>(
        '/login',
        data: {'phone': '1234567890', 'authToken': 'request-secret'},
        options: Options(headers: {'Authorization': 'Bearer abc'}),
      );

      final log = manager.logValues().single;
      expect(log.request?.headers?['Authorization'], 'Hidden');
      expect(log.request?.body, {'phone': '1234567890', 'authToken': 'Hidden'});
      final responseData = log.response?.data as Map<String, dynamic>;
      expect(responseData['accessToken'], 'Hidden');
      expect((responseData['user'] as Map)['refreshToken'], 'Hidden');
      expect((responseData['user'] as Map)['name'], 'John');
    },
  );

  group('standard redaction', () {
    test('hides a secret query value in every stored url', () async {
      final dio = buildDio(
        (_) async => FakeAdapter.json({'message': 'gone'}, status: 410),
      );

      await expectLater(
        dio.get<dynamic>(
          '/tasks',
          queryParameters: {'access_token': 'query-secret', 'page': 2},
        ),
        throwsA(isA<DioException>()),
      );

      final log = manager.logValues().single;
      final urls = [log.request?.url, log.error?.url, log.error?.response?.url];
      for (final url in urls) {
        expect(url?.queryParameters, {'access_token': 'Hidden', 'page': '2'});
      }
      expect(log.request?.params, {'access_token': 'Hidden', 'page': 2});
    });

    test('hides the query in the response url', () async {
      final dio = buildDio((_) async => FakeAdapter.json({'ok': true}));

      await dio.get<dynamic>('/a', queryParameters: {'apiKey': 'k-secret'});

      final response = manager.logValues().single.response;
      expect(response?.url.queryParameters, {'apiKey': 'Hidden'});
    });

    test('a 4xx echoing the password stores no secret anywhere', () async {
      const secret = 'p4ss-w0rd';
      final dio = buildDio(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'message': 'Invalid credentials',
            'echo': {'password': secret},
          }),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'set-cookie': ['session=$secret'],
          },
        ),
      );

      await expectLater(
        dio.post<dynamic>(
          '/login',
          data: {'login': 'john', 'password': secret},
          queryParameters: {'otp': secret},
          options: Options(headers: {'Cookie': 'session=$secret'}),
        ),
        throwsA(isA<DioException>()),
      );

      final log = manager.logValues().single;
      expect(log.error?.statusCode, 401);
      expect(_dump(log), isNot(contains(secret)));
    });
  });

  test('captures an HTTP error with its status code', () async {
    final dio = buildDio(
      (_) async => FakeAdapter.json({'message': 'boom'}, status: 500),
    );

    await expectLater(dio.get<dynamic>('/tasks'), throwsA(isA<DioException>()));

    final log = manager.logValues().single;
    expect(log.error?.statusCode, 500);
    expect(log.status, RequestStatus.error);
  });

  test('flags a socket failure as no-internet', () async {
    final dio = buildDio(
      (_) async => throw const SocketException(
        'Failed host lookup',
        osError: OSError('No address associated with hostname', 7),
      ),
    );

    await expectLater(dio.get<dynamic>('/tasks'), throwsA(isA<DioException>()));

    final log = manager.logValues().single;
    expect(log.status, RequestStatus.noInternet);
  });

  test('keeps only the 50 newest calls', () async {
    final dio = buildDio((_) async => FakeAdapter.json({'ok': true}));

    for (var i = 0; i < 53; i++) {
      await dio.get<dynamic>('/item/$i');
    }

    final paths = manager.logValues().map(
      (HttpBean log) => log.request?.url.path,
    );
    expect(paths.length, 50);
    expect(paths, isNot(contains('/item/0')));
    expect(paths, contains('/item/52'));
  });

  test('cleanHTTP empties the log', () async {
    final dio = buildDio((_) async => FakeAdapter.json({}));
    await dio.get<dynamic>('/a');
    expect(manager.logValues(), hasLength(1));

    manager.cleanHTTP();

    expect(manager.logValues(), isEmpty);
  });

  group('error payloads', () {
    test('pairs an HTTP error with its request and redacted body', () async {
      final dio = buildDio(
        (_) async => FakeAdapter.json({
          'message': 'Not found',
          'accessToken': 'leaked',
        }, status: 404),
      );

      await expectLater(
        dio.get<dynamic>('/tasks/1'),
        throwsA(isA<DioException>()),
      );

      final log = manager.logValues().single;
      expect(log.request?.url.path, '/tasks/1');
      expect(log.error?.errorType, 'badResponse');
      expect(log.error?.errorMessage, contains('404'));
      expect(log.error?.errorData, {
        'message': 'Not found',
        'accessToken': 'Hidden',
      });
      expect(log.error?.response?.statusCode, 404);
      expect(log.error?.duration, isNotNull);
      expect(log.response, isNull);
    });

    test('keeps a Map error object as redacted error data', () async {
      final dio = buildDio(
        (options) async => throw DioException(
          requestOptions: options,
          error: {'reason': 'E42', 'accessToken': 'leaked'},
        ),
      );

      await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));

      final error = manager.logValues().single.error;
      expect(error?.errorType, 'unknown');
      expect(error?.errorData, {'reason': 'E42', 'accessToken': 'Hidden'});
    });

    test(
      'names an opaque error by its type instead of "Instance of"',
      () async {
        final dio = buildDio((_) async => throw _OpaqueError());

        await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));

        final error = manager.logValues().single.error;
        expect(error?.errorMessage, '_OpaqueError');
        expect(error?.errorData, '_OpaqueError');
      },
    );
  });

  group('behind AppErrorInterceptor (the real app chain)', () {
    Dio buildAppDio(Future<ResponseBody> Function(RequestOptions) handler) {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
      dio.httpClientAdapter = FakeAdapter(handler);
      dio.interceptors
        ..add(const AppErrorInterceptor())
        ..add(RequestLogger.dioInterceptor());

      return dio;
    }

    test('an HTTP error keeps its status, type and the server body', () async {
      final dio = buildAppDio(
        (_) async => FakeAdapter.json({'message': 'Not found'}, status: 404),
      );

      await expectLater(
        dio.get<dynamic>('/tasks/1'),
        throwsA(isA<DioException>()),
      );

      final error = manager.logValues().single.error;
      expect(error?.statusCode, 404);
      expect(error?.errorType, 'badResponse');
      expect(error?.errorData, {'message': 'Not found'});
      expect(error?.errorMessage, isNotNull);
    });

    test('a connection failure keeps a readable message and type', () async {
      final dio = buildAppDio(
        (options) async => throw DioException.connectionError(
          requestOptions: options,
          reason: 'Failed host lookup',
          error: const SocketException(
            'Failed host lookup',
            osError: OSError('No address associated with hostname', 7),
          ),
        ),
      );

      await expectLater(
        dio.get<dynamic>('/tasks'),
        throwsA(isA<DioException>()),
      );

      final log = manager.logValues().single;
      expect(log.error?.statusCode, isNull);
      expect(log.error?.errorType, 'connectionError');
      expect(log.error?.errorMessage, contains('Failed host lookup'));
      expect(log.error?.errorData.toString(), isNot(startsWith('Instance of')));
      expect(log.status, RequestStatus.noInternet);
    });
  });
}

class _OpaqueError {}

/// Every stored part of a call as one string, so a test can assert a secret appears nowhere.
String _dump(HttpBean log) {
  final request = log.request;
  final response = log.response;
  final error = log.error;

  return [
    request?.url,
    request?.headers,
    request?.params,
    request?.body,
    response?.url,
    response?.headers,
    response?.data,
    error?.url,
    error?.headers,
    error?.errorMessage,
    error?.errorData,
    error?.response?.url,
    error?.response?.headers,
    error?.response?.data,
  ].join('\n');
}
