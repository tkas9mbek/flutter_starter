import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/data/request_log_status.dart';

void main() {
  final time = DateTime(2026);
  final pending = RequestLogEntry(
    id: 1,
    startedAt: time,
    request: RequestLogRequest(
      method: 'GET',
      uri: Uri.parse('https://api.test/tasks?page=2&tag=a&tag=b'),
    ),
  );

  RequestLogEntry finished({int? statusCode, RequestLogError? error}) =>
      pending.complete(
        duration: const Duration(milliseconds: 10),
        response: statusCode == null
            ? null
            : RequestLogResponse(receivedAt: time, statusCode: statusCode),
        error: error,
      );

  final cases = <String, (RequestLogEntry, RequestLogStatus)>{
    'no answer yet is sending': (pending, RequestLogStatus.sending),
    'a 2xx response is success': (
      finished(statusCode: 200),
      RequestLogStatus.success,
    ),
    'a 4xx response is a client error': (
      finished(statusCode: 404),
      RequestLogStatus.clientError,
    ),
    'a 5xx response is a server error': (
      finished(statusCode: 503),
      RequestLogStatus.serverError,
    ),
    'an error decides over the response': (
      finished(
        statusCode: 500,
        error: const RequestLogError(
          type: 'connectionError',
          status: RequestLogStatus.noInternet,
        ),
      ),
      RequestLogStatus.noInternet,
    ),
    'a retried attempt is failed': (
      finished(error: const RequestLogError.retried()),
      RequestLogStatus.failed,
    ),
  };

  cases.forEach((name, testCase) {
    final (entry, expected) = testCase;

    test('status: $name', () => expect(entry.status, expected));
  });

  test('complete keeps id, start and request and ends pending', () {
    final done = finished(statusCode: 200);

    expect(pending.isPending, isTrue);
    expect(done.isPending, isFalse);
    expect(done.id, pending.id);
    expect(done.startedAt, pending.startedAt);
    expect(done.request, same(pending.request));
    expect(done.duration, const Duration(milliseconds: 10));
  });

  test(
    'query flattens single values and keeps repeated ones',
    () => expect(pending.request.query, {
      'page': '2',
      'tag': ['a', 'b'],
    }),
  );
}
