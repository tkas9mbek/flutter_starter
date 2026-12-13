import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_status.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';

void main() {
  late RequestLogger logger;

  List<RequestLogEntry> entries() => logger.store.entries.value;

  Dio buildDio(
    Future<ResponseBody> Function(RequestOptions) handler, {
    List<Interceptor> before = const [],
  }) {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio.httpClientAdapter = FakeHttpClientAdapter(handler);
    dio.interceptors
      ..addAll(before)
      ..add(logger.interceptor);

    return dio;
  }

  setUp(() => logger = RequestLogger());

  test('captures a request and its response with timing', () async {
    final dio = buildDio((_) async => jsonBody({'name': 'John'}));

    await dio.get<dynamic>('/profile', queryParameters: {'page': 1});

    final entry = entries().single;
    expect(entry.request.method, 'GET');
    expect(entry.request.uri.path, '/profile');
    expect(entry.request.query, {'page': '1'});
    expect(entry.response?.statusCode, 200);
    expect(entry.response?.body, {'name': 'John'});
    expect(entry.duration, isNotNull);
    expect(entry.status, RequestLogStatus.success);
  });

  test('dioInterceptor() feeds the shared instance store', () async {
    final shared = RequestLogger.instance.store..clear();
    addTearDown(shared.clear);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeHttpClientAdapter((_) async => jsonBody({}))
      ..interceptors.add(RequestLogger.dioInterceptor());

    await dio.get<dynamic>('/a');

    expect(
      RequestLogger.dioInterceptor(),
      same(RequestLogger.dioInterceptor()),
    );
    expect(shared.entries.value.single.request.uri.path, '/a');
  });

  test(
    'redacts the auth header and token fields in request and response',
    () async {
      final dio = buildDio(
        (_) async => jsonBody({
          'accessToken': 'response-secret',
          'user': {'refreshToken': 'nested-secret', 'name': 'John'},
        }),
      );

      await dio.post<dynamic>(
        '/login',
        data: {'phone': '1234567890', 'authToken': 'request-secret'},
        options: Options(headers: {'Authorization': 'Bearer abc'}),
      );

      final entry = entries().single;
      expect(entry.request.headers['Authorization'], 'Hidden');
      expect(entry.request.body, {
        'phone': '1234567890',
        'authToken': 'Hidden',
      });
      final responseData = entry.response!.body! as Map<String, dynamic>;
      expect(responseData['accessToken'], 'Hidden');
      expect((responseData['user'] as Map)['refreshToken'], 'Hidden');
      expect((responseData['user'] as Map)['name'], 'John');
    },
  );

  test('normalizes a JSON text body before redacting it', () async {
    final dio = buildDio((_) async => jsonBody({}));

    await dio.post<dynamic>('/login', data: '{"password": "p", "login": "j"}');

    expect(entries().single.request.body, {'password': 'Hidden', 'login': 'j'});
  });

  test('describes a FormData body by fields and file names', () async {
    final dio = buildDio((_) async => jsonBody({}));

    await dio.post<dynamic>(
      '/upload',
      data: FormData.fromMap({
        'password': 'p',
        'file': MultipartFile.fromBytes([1, 2], filename: 'a.png'),
      }),
    );

    final request = entries().single.request;
    final body = request.body! as Map<String, dynamic>;
    expect(request.contentType, startsWith('multipart/form-data'));
    expect(body['fields'], {'password': 'Hidden'});
    expect(body['files'], [containsPair('filename', 'a.png')]);
  });

  group('standard redaction', () {
    test('hides a secret query value in the stored url', () async {
      final dio = buildDio(
        (_) async => jsonBody({'message': 'gone'}, statusCode: 410),
      );

      await expectLater(
        dio.get<dynamic>(
          '/tasks',
          queryParameters: {'access_token': 'query-secret', 'page': 2},
        ),
        throwsA(isA<DioException>()),
      );

      final entry = entries().single;
      expect(entry.request.uri.queryParameters, {
        'access_token': 'Hidden',
        'page': '2',
      });
      expect(_dump(entry), isNot(contains('query-secret')));
    });

    test('an error text quoting the url keeps its query hidden', () async {
      final dio = buildDio(
        (options) async =>
            throw HttpException('Connection closed', uri: options.uri),
      );

      await expectLater(
        dio.get<dynamic>('/tasks', queryParameters: {'token': 'url-secret'}),
        throwsA(isA<DioException>()),
      );

      final entry = entries().single;
      expect(entry.error?.message, contains('token=Hidden'));
      expect(_dump(entry), isNot(contains('url-secret')));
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

      final entry = entries().single;
      expect(entry.error?.statusCode, 401);
      expect(_dump(entry), isNot(contains(secret)));
    });
  });

  test('captures an HTTP error with its status code', () async {
    final dio = buildDio(
      (_) async => jsonBody({'message': 'boom'}, statusCode: 500),
    );

    await expectLater(dio.get<dynamic>('/tasks'), throwsA(isA<DioException>()));

    final entry = entries().single;
    expect(entry.error?.statusCode, 500);
    expect(entry.status, RequestLogStatus.serverError);
  });

  test('flags a socket failure as no-internet', () async {
    final dio = buildDio(
      (_) async => throw const SocketException(
        'Failed host lookup',
        osError: OSError('No address associated with hostname', 7),
      ),
    );

    await expectLater(dio.get<dynamic>('/tasks'), throwsA(isA<DioException>()));

    final entry = entries().single;
    expect(entry.error?.osErrorCode, 7);
    expect(entry.status, RequestLogStatus.noInternet);
  });

  test('a cancelled call is cancelled, not failed', () async {
    final dio = buildDio(
      (options) async => throw DioException.requestCancelled(
        requestOptions: options,
        reason: 'user left',
      ),
    );

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));

    expect(entries().single.status, RequestLogStatus.cancelled);
  });

  test('a retry ahead of the logger stores both attempts', () async {
    var calls = 0;
    late Dio dio;
    dio = buildDio(
      (_) async =>
          calls++ == 0 ? jsonBody({}, statusCode: 503) : jsonBody({'ok': true}),
      before: [
        InterceptorsWrapper(
          onError: (error, handler) async {
            if (calls > 1) {
              return handler.next(error);
            }

            handler.resolve(await dio.fetch<dynamic>(error.requestOptions));
          },
        ),
      ],
    );

    await dio.get<dynamic>('/flaky');

    final [retry, first] = entries();
    expect(first.error?.isRetried, isTrue);
    expect(retry.status, RequestLogStatus.success);
  });

  group('error payloads', () {
    test('pairs an HTTP error with its response and redacted body', () async {
      final dio = buildDio(
        (_) async => jsonBody({
          'message': 'Not found',
          'accessToken': 'leaked',
        }, statusCode: 404),
      );

      await expectLater(
        dio.get<dynamic>('/tasks/1'),
        throwsA(isA<DioException>()),
      );

      final entry = entries().single;
      expect(entry.request.uri.path, '/tasks/1');
      expect(entry.error?.type, 'badResponse');
      expect(entry.error?.message, contains('404'));
      expect(entry.response?.statusCode, 404);
      expect(entry.response?.body, {
        'message': 'Not found',
        'accessToken': 'Hidden',
      });
      expect(entry.duration, isNotNull);
      expect(entry.status, RequestLogStatus.clientError);
    });

    test('keeps a Map error object as a redacted cause', () async {
      final dio = buildDio(
        (options) async => throw DioException(
          requestOptions: options,
          error: {'reason': 'E42', 'accessToken': 'leaked'},
        ),
      );

      await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));

      final error = entries().single.error;
      expect(error?.type, 'unknown');
      expect(error?.cause, {'reason': 'E42', 'accessToken': 'Hidden'});
    });

    test(
      'names an opaque error by its type instead of "Instance of"',
      () async {
        final dio = buildDio((_) async => throw _OpaqueError());

        await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));

        final error = entries().single.error;
        expect(error?.message, '<_OpaqueError: not representable>');
        expect(error?.cause, '<_OpaqueError: not representable>');
      },
    );
  });

  group('behind AppErrorInterceptor (the real app chain)', () {
    Dio buildAppDio(Future<ResponseBody> Function(RequestOptions) handler) =>
        buildDio(handler, before: [const AppErrorInterceptor()]);

    test('an HTTP error keeps its status, type and the server body', () async {
      final dio = buildAppDio(
        (_) async => jsonBody({'message': 'Not found'}, statusCode: 404),
      );

      await expectLater(
        dio.get<dynamic>('/tasks/1'),
        throwsA(isA<DioException>()),
      );

      final entry = entries().single;
      expect(entry.error?.statusCode, 404);
      expect(entry.error?.type, 'badResponse');
      expect(entry.error?.message, isNotNull);
      expect(entry.response?.body, {'message': 'Not found'});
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

      final entry = entries().single;
      expect(entry.error?.statusCode, isNull);
      expect(entry.error?.type, 'connectionError');
      expect(entry.error?.message, contains('Failed host lookup'));
      expect('${entry.error?.cause}', isNot(startsWith('Instance of')));
      expect(entry.status, RequestLogStatus.noInternet);
    });
  });
}

class _OpaqueError {}

// Every stored part of a call as one string, so a test can assert a secret appears nowhere.
String _dump(RequestLogEntry entry) {
  final RequestLogEntry(:request, :response, :error) = entry;

  return [
    request.uri,
    request.headers,
    request.body,
    response?.headers,
    response?.body,
    error?.message,
    error?.cause,
  ].join('\n');
}
