import 'package:dio/dio.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/store/request_log_store.dart';

/// Tags each attempt in its request options, so its response or error finds the entry the request opened.
final class RequestLogAttemptTracker {
  RequestLogAttemptTracker(this._store);

  // Ids live in the options' extra, not in their hash code: hashes collide and a retry re-sends the same options.
  static const _idKey = '__request_logger_id';
  static const _skipKey = '__request_logger_skip';
  static const _stopwatchKey = '__request_logger_stopwatch';

  final RequestLogStore _store;
  var _lastId = 0;

  void skip(RequestOptions options) => options.extra
    ..remove(_idKey)
    ..[_skipKey] = true;

  void open(RequestOptions options, RequestLogRequest request) {
    final id = ++_lastId;
    options.extra
      ..remove(_skipKey)
      ..[_idKey] = id
      ..[_stopwatchKey] = (Stopwatch()..start());
    _store.add(
      RequestLogEntry(id: id, startedAt: DateTime.now(), request: request),
    );
  }

  /// Completes the pending entry of [options]; a skipped, evicted or already finished one is left alone.
  /// Never throws: a failing [complete] loses the log, never the response or error that goes on.
  void close(
    RequestOptions options,
    RequestLogEntry Function(RequestLogEntry entry, Duration duration) complete,
  ) {
    try {
      final extra = options.extra;
      final id = extra[_idKey];

      if (extra[_skipKey] == true || id is! int) {
        return;
      }

      final entry = _store.find(id);

      if (entry == null || !entry.isPending) {
        return;
      }

      final stopwatch = extra[_stopwatchKey];
      final elapsed = stopwatch is Stopwatch
          ? stopwatch.elapsed
          : Duration.zero;
      _store.update(complete(entry, elapsed));
    } catch (_) {
      // Logging is best effort inside someone else's request.
    }
  }
}
