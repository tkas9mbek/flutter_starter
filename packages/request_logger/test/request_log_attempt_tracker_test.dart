import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_status.dart';
import 'package:request_logger/interceptor/dio_log_interceptor.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';
import 'package:request_logger/store/request_log_store.dart';

void main() {
  RequestOptions options(String path) =>
      RequestOptions(baseUrl: 'https://api.test', path: path);

  Response<Object?> ok(RequestOptions options) =>
      Response(requestOptions: options, statusCode: 200, data: {'ok': true});

  group('attempts', () {
    late InMemoryRequestLogStore store;
    late DioLogInterceptor interceptor;

    setUp(() {
      store = InMemoryRequestLogStore();
      interceptor = DioLogInterceptor(store: store);
    });

    tearDown(() => store.dispose());

    test('a response completes its pending entry with a duration', () async {
      final sent = options('/a');

      await interceptor.onRequest(sent, _RequestHandler());
      interceptor.onResponse(ok(sent), _ResponseHandler());

      final entry = store.entries.value.single;
      expect(entry.status, RequestLogStatus.success);
      expect(entry.response?.statusCode, 200);
      expect(entry.duration, isNotNull);
    });

    test(
      'the same options sent twice give two entries, the first retried',
      () async {
        final sent = options('/a');

        await interceptor.onRequest(sent, _RequestHandler());
        await interceptor.onRequest(sent, _RequestHandler());
        interceptor.onResponse(ok(sent), _ResponseHandler());

        final [retry, first] = store.entries.value;
        expect(first.error?.isRetried, isTrue);
        expect(first.status, RequestLogStatus.failed);
        expect(first.duration, isNotNull);
        expect(retry.id, isNot(first.id));
        expect(retry.status, RequestLogStatus.success);
      },
    );

    test('a response for an evicted entry is ignored', () async {
      final small = InMemoryRequestLogStore(capacity: 1);
      addTearDown(small.dispose);
      final logger = DioLogInterceptor(store: small);
      final evicted = options('/old');
      final kept = options('/new');

      await logger.onRequest(evicted, _RequestHandler());
      await logger.onRequest(kept, _RequestHandler());
      logger.onResponse(ok(evicted), _ResponseHandler());

      final entry = small.entries.value.single;
      expect(entry.request.uri.path, '/new');
      expect(entry.isPending, isTrue);
    });

    test('a second answer for a finished entry is ignored', () async {
      final sent = options('/a');

      await interceptor.onRequest(sent, _RequestHandler());
      interceptor
        ..onResponse(ok(sent), _ResponseHandler())
        ..onError(
          DioException(requestOptions: sent, error: 'late'),
          _ErrorHandler(),
        );

      expect(store.entries.value.single.status, RequestLogStatus.success);
    });
  });

  group('a capture that throws still continues the call once', () {
    final interceptor = DioLogInterceptor(store: _ThrowingStore());

    test('request', () async {
      final handler = _RequestHandler();
      final sent = options('/a');

      await interceptor.onRequest(sent, handler);

      expect(handler.calls, [sent]);
    });

    test('response', () async {
      final handler = _ResponseHandler();
      final sent = options('/a');
      final response = ok(sent);
      await interceptor.onRequest(sent, _RequestHandler());

      interceptor.onResponse(response, handler);

      expect(handler.calls, [response]);
    });

    test('error', () async {
      final handler = _ErrorHandler();
      final sent = options('/a');
      await interceptor.onRequest(sent, _RequestHandler());
      final error = DioException.badResponse(
        statusCode: 500,
        requestOptions: sent,
        response: Response(requestOptions: sent, statusCode: 500),
      );

      interceptor.onError(error, handler);

      expect(handler.calls, [error]);
    });
  });
}

final class _RequestHandler extends RequestInterceptorHandler {
  final calls = <RequestOptions>[];

  @override
  void next(RequestOptions requestOptions) => calls.add(requestOptions);
}

final class _ResponseHandler extends ResponseInterceptorHandler {
  final calls = <Response<dynamic>>[];

  @override
  void next(Response<dynamic> response) => calls.add(response);
}

final class _ErrorHandler extends ErrorInterceptorHandler {
  final calls = <DioException>[];

  @override
  void next(DioException error) => calls.add(error);
}

final class _ThrowingStore implements RequestLogStore {
  @override
  ValueListenable<List<RequestLogEntry>> get entries => throw StateError('x');

  @override
  void add(RequestLogEntry entry) => throw StateError('add');

  @override
  void update(RequestLogEntry entry) => throw StateError('update');

  @override
  RequestLogEntry? find(int id) => throw StateError('find');

  @override
  void clear() => throw StateError('clear');
}
