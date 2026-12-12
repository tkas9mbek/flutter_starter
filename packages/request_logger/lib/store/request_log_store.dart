import 'package:flutter/foundation.dart';
import 'package:request_logger/data/request_log_entry.dart';

/// Holds the captured calls, newest first; never persisted, so a log never outlives the app process.
abstract interface class RequestLogStore {
  /// Every change publishes a new unmodifiable list, so any number of listeners can rebuild from it.
  ValueListenable<List<RequestLogEntry>> get entries;

  void add(RequestLogEntry entry);

  /// Replaces the entry with the same id; an entry already evicted stays gone.
  void update(RequestLogEntry entry);

  RequestLogEntry? find(int id);

  void clear();
}
