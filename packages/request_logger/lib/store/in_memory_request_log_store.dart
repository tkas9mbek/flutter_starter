import 'package:flutter/foundation.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/store/request_log_store.dart';

/// Keeps the newest [capacity] calls in memory and evicts the oldest.
final class InMemoryRequestLogStore implements RequestLogStore {
  InMemoryRequestLogStore({this.capacity = defaultCapacity})
    : assert(capacity > 0, 'A store must keep at least one entry');

  static const defaultCapacity = 100;

  final int capacity;
  final _entries = ValueNotifier<List<RequestLogEntry>>(const []);

  @override
  ValueListenable<List<RequestLogEntry>> get entries => _entries;

  @override
  void add(RequestLogEntry entry) => _entries.value = List.unmodifiable(
    [entry, ..._entries.value].take(capacity),
  );

  @override
  void update(RequestLogEntry entry) {
    final current = _entries.value;
    final index = current.indexWhere((stored) => stored.id == entry.id);

    if (index < 0) {
      return;
    }

    _entries.value = List.unmodifiable([...current]..[index] = entry);
  }

  @override
  RequestLogEntry? find(int id) =>
      _entries.value.where((entry) => entry.id == id).firstOrNull;

  @override
  void clear() => _entries.value = const [];

  void dispose() => _entries.dispose();
}
