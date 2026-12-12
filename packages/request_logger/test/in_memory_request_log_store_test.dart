import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/data/request_log_entry.dart';
import 'package:request_logger/data/request_log_request.dart';
import 'package:request_logger/data/request_log_response.dart';
import 'package:request_logger/store/in_memory_request_log_store.dart';

void main() {
  late InMemoryRequestLogStore store;

  RequestLogEntry entry(int id) => RequestLogEntry(
    id: id,
    startedAt: DateTime(2026),
    request: RequestLogRequest(
      method: 'GET',
      uri: Uri.parse('https://api.test/$id'),
    ),
  );

  List<int> ids() => store.entries.value.map((entry) => entry.id).toList();

  setUp(() => store = InMemoryRequestLogStore(capacity: 3));

  tearDown(() => store.dispose());

  test('lists entries newest first', () {
    store
      ..add(entry(1))
      ..add(entry(2));

    expect(ids(), [2, 1]);
  });

  test('evicts the oldest entry once capacity is reached', () {
    for (var id = 1; id <= 4; id++) {
      store.add(entry(id));
    }

    expect(ids(), [4, 3, 2]);
    expect(store.find(1), isNull);
  });

  test('update replaces the entry with the same id', () {
    store.add(entry(1));
    final done = entry(1).complete(
      duration: const Duration(milliseconds: 5),
      response: RequestLogResponse(receivedAt: DateTime(2026), statusCode: 200),
    );

    store.update(done);

    expect(store.find(1), same(done));
  });

  test('update of an evicted entry is ignored', () {
    store.add(entry(2));

    store.update(entry(1));

    expect(ids(), [2]);
  });

  test('notifies every listener on add, update and clear', () {
    var first = 0;
    var second = 0;
    store.entries
      ..addListener(() => first++)
      ..addListener(() => second++);

    store
      ..add(entry(1))
      ..update(entry(1))
      ..clear();

    expect(first, 3);
    expect(second, 3);
    expect(store.entries.value, isEmpty);
  });

  test('a published list is unmodifiable', () {
    store.add(entry(1));

    expect(() => store.entries.value.add(entry(2)), throwsUnsupportedError);
  });
}
