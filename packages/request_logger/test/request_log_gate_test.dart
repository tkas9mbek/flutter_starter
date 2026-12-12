import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/gate/request_log_gate.dart';
import 'package:starter_test_support/fake_http_client_adapter.dart';

void main() {
  Future<(RequestLogger, Response<dynamic>)> send(RequestLogGate gate) async {
    final logger = RequestLogger(gate: gate);
    final adapter = FakeHttpClientAdapter(
      (_) async => FakeHttpClientAdapter.json({'ok': true}),
    );
    final dio = fakeDio(adapter, interceptors: [logger.interceptor]);

    return (logger, await dio.get<dynamic>('https://api.test/a'));
  }

  test('an open gate stores the call', () async {
    final (logger, _) = await send(const RequestLogGate.always());

    expect(logger.store.entries.value, hasLength(1));
  });

  test('a closed gate stores nothing and the call still completes', () async {
    final (logger, response) = await send(const RequestLogGate.never());

    expect(response.data, {'ok': true});
    expect(logger.store.entries.value, isEmpty);
  });

  test('a gate that throws counts as closed', () async {
    final (logger, response) = await send(_ThrowingGate());

    expect(response.statusCode, 200);
    expect(logger.store.entries.value, isEmpty);
  });
}

class _ThrowingGate implements RequestLogGate {
  @override
  Future<bool> isEnabled() async => throw StateError('remote check failed');
}
