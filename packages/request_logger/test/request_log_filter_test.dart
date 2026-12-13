import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_error.dart';
import 'package:request_logger/data/request_log_filter.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/data/request_log_status.dart';

RequestLogEntry _entry({
  String method = 'GET',
  String path = '/tasks',
  int? code,
  RequestLogError? error,
  bool pending = false,
}) => RequestLogEntry(
  id: 1,
  startedAt: DateTime(2026),
  request: RequestLogRequest(
    method: method,
    uri: Uri.parse('https://api.test$path'),
  ),
  response: pending || code == null
      ? null
      : RequestLogResponse(receivedAt: DateTime(2026), statusCode: code),
  error: error,
);

void main() {
  final success = _entry(code: 200);
  final failed = _entry(code: 500);
  final offline = _entry(
    error: const RequestLogError(
      type: 'connectionError',
      status: RequestLogStatus.noInternet,
    ),
  );
  final pending = _entry(pending: true);
  final cancelled = _entry(
    error: const RequestLogError(
      type: 'cancel',
      status: RequestLogStatus.cancelled,
    ),
  );

  group('RequestLogFilter.accepts', () {
    test(
      'all accepts every kind',
      () => expect(
        [success, failed, offline, pending].every(RequestLogFilter.all.accepts),
        isTrue,
      ),
    );

    test('success accepts only a finished call that did not fail', () {
      expect(RequestLogFilter.success.accepts(success), isTrue);
      expect(RequestLogFilter.success.accepts(failed), isFalse);
      expect(RequestLogFilter.success.accepts(offline), isFalse);
      expect(RequestLogFilter.success.accepts(pending), isFalse);
      expect(RequestLogFilter.success.accepts(cancelled), isFalse);
    });

    test('failed accepts error codes, transport failures and cancels', () {
      expect(RequestLogFilter.failed.accepts(failed), isTrue);
      expect(RequestLogFilter.failed.accepts(offline), isTrue);
      expect(RequestLogFilter.failed.accepts(cancelled), isTrue);
      expect(RequestLogFilter.failed.accepts(success), isFalse);
      expect(RequestLogFilter.failed.accepts(pending), isFalse);
    });

    test('pending accepts only an in-flight call', () {
      expect(RequestLogFilter.pending.accepts(pending), isTrue);
      expect(RequestLogFilter.pending.accepts(success), isFalse);
      expect(RequestLogFilter.pending.accepts(failed), isFalse);
    });
  });

  group('RequestLogEntry.matches', () {
    test('an empty or blank query matches everything', () {
      expect(success.matches(''), isTrue);
      expect(success.matches('   '), isTrue);
    });

    test('matches a path substring ignoring case', () {
      expect(_entry(path: '/Profile/avatar').matches('profile/AV'), isTrue);
      expect(_entry(path: '/profile').matches('tasks'), isFalse);
    });

    test('matches the method and the status code', () {
      expect(_entry(method: 'DELETE').matches('delete'), isTrue);
      expect(failed.matches('500'), isTrue);
      expect(success.matches('404'), isFalse);
    });
  });
}
