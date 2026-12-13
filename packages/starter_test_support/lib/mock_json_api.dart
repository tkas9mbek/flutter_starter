import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';
import 'package:starter_test_support/recorded_request.dart';
import 'package:starter_toolkit/data/client/dio_api_client.dart';
import 'package:starter_toolkit/data/client/http_method.dart';
import 'package:starter_toolkit/data/interceptor/app_error_interceptor.dart';

/// A real [DioApiClient] whose adapter answers routes with raw JSON, so the
/// data source's `fromJson`/`toJson` run for real. Routes match method + path.
class MockJsonApi {
  MockJsonApi({
    this.baseUrl = 'https://api.example.com',
    this.mapErrors = false,
  }) {
    reset();
  }

  final String baseUrl;

  /// Adds [AppErrorInterceptor], so a failure's `DioException.error` is the
  /// `AppException` the app's repositories would see.
  final bool mapErrors;

  /// Requests received, in order; held calls are recorded before they answer.
  final requests = <RecordedRequest>[];

  final _replies = <(HttpMethod, String), ResponseBody Function()>{};
  final _held = <(HttpMethod?, String), Completer<void>>{};

  late Dio _dio;
  late DioApiClient _apiClient;

  Dio get dio => _dio;

  DioApiClient get apiClient => _apiClient;

  /// Fresh [dio] and [apiClient] with no replies and no recorded requests.
  void reset() {
    requests.clear();
    _replies.clear();
    _held.clear();
    _dio = fakeDio(
      FakeHttpClientAdapter(_respond),
      interceptors: [
        if (mapErrors) ...[const _AppErrorMapping()],
      ],
    );
    _apiClient = DioApiClient(dio: _dio, baseUrl: baseUrl);
  }

  /// Answers [method] on [path] with [json]; a 2xx [statusCode] succeeds.
  void reply(
    String path,
    Object? json, {
    HttpMethod method = HttpMethod.get,
    int statusCode = 200,
  }) => _replies[(method, path)] = () => jsonBody(json, statusCode: statusCode);

  /// Answers [method] on [path] with an error status and [errorBody].
  void fail(
    String path, {
    HttpMethod method = HttpMethod.get,
    int statusCode = 500,
    Object? errorBody = const {'message': 'Internal server error'},
  }) => reply(path, errorBody, method: method, statusCode: statusCode);

  /// Answers successive calls with [turns] in order, then repeats the last.
  void replyInTurn(
    String path,
    List<Object?> turns, {
    HttpMethod method = HttpMethod.get,
  }) {
    final queue = Queue.of(turns);
    _replies[(method, path)] = () =>
        jsonBody(queue.length > 1 ? queue.removeFirst() : queue.single);
  }

  /// Holds the next call to [path] (only a [method] one, if given) until the
  /// returned completer completes.
  Completer<void> hold(String path, {HttpMethod? method}) =>
      _held[(method, path)] = Completer<void>();

  Future<ResponseBody> _respond(RequestOptions options) async {
    final request = RecordedRequest.fromOptions(options, baseUrl: baseUrl);
    requests.add(request);
    final RecordedRequest(:method, :path) = request;
    final reply =
        _replies[(method, path)] ??
        (throw StateError(
          'MockJsonApi has no reply for ${method.name.toUpperCase()} $path',
        ));
    // Built before the hold, so a held call keeps its turn in request order.
    final response = reply();
    final held = _held.remove((method, path)) ?? _held.remove((null, path));
    await held?.future;

    return response;
  }
}

// Passes a missing reply's StateError on: AppErrorInterceptor would turn it into a ServerException and hide it.
class _AppErrorMapping extends Interceptor {
  const _AppErrorMapping();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) =>
      err.error is StateError
      ? handler.next(err)
      : const AppErrorInterceptor().onError(err, handler);
}
