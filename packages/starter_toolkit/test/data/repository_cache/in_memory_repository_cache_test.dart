import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';

void main() {
  late InMemoryRepositoryCache cache;
  late DateTime now;

  setUp(() {
    now = DateTime(2026);
    cache = InMemoryRepositoryCache(clock: () => now);
  });

  test('miss runs fetch and returns its value', () async {
    var callCount = 0;

    final result = await cache.getOrFetch(() async {
      callCount++;

      return 'value';
    }, key: 'key');

    expect(result, 'value');
    expect(callCount, 1);
  });

  test(
    'second call within TTL returns cached value without re-fetching',
    () async {
      var callCount = 0;

      Future<String> fetch() async {
        callCount++;

        return 'value';
      }

      final first = await cache.getOrFetch(fetch, key: 'key');
      final second = await cache.getOrFetch(fetch, key: 'key');

      expect(first, 'value');
      expect(second, 'value');
      expect(callCount, 1);
    },
  );

  test('expired entry refetches', () async {
    var callCount = 0;

    Future<String> fetch() async {
      callCount++;

      return 'value-$callCount';
    }

    final first = await cache.getOrFetch(
      fetch,
      key: 'key',
      ttl: const Duration(milliseconds: 5),
    );
    now = now.add(const Duration(milliseconds: 6));
    final second = await cache.getOrFetch(
      fetch,
      key: 'key',
      ttl: const Duration(milliseconds: 5),
    );

    expect(first, 'value-1');
    expect(second, 'value-2');
    expect(callCount, 2);
  });

  test('per-call ttl overrides defaultTtl', () async {
    cache = InMemoryRepositoryCache(
      defaultTtl: const Duration(hours: 1),
      clock: () => now,
    );
    var callCount = 0;

    Future<String> fetch() async {
      callCount++;

      return 'value';
    }

    await cache.getOrFetch(
      fetch,
      key: 'key',
      ttl: const Duration(milliseconds: 5),
    );
    now = now.add(const Duration(milliseconds: 6));
    await cache.getOrFetch(
      fetch,
      key: 'key',
      ttl: const Duration(milliseconds: 5),
    );

    expect(callCount, 2);
  });

  test('invalidate(key) forces refetch for that key only', () async {
    var aCount = 0;
    var bCount = 0;

    Future<String> fetchA() async {
      aCount++;

      return 'a';
    }

    Future<String> fetchB() async {
      bCount++;

      return 'b';
    }

    await cache.getOrFetch(fetchA, key: 'a');
    await cache.getOrFetch(fetchB, key: 'b');

    cache.invalidate('a');

    await cache.getOrFetch(fetchA, key: 'a');
    await cache.getOrFetch(fetchB, key: 'b');

    expect(aCount, 2);
    expect(bCount, 1);
  });

  test('invalidate() clears all entries', () async {
    var aCount = 0;
    var bCount = 0;

    Future<String> fetchA() async {
      aCount++;

      return 'a';
    }

    Future<String> fetchB() async {
      bCount++;

      return 'b';
    }

    await cache.getOrFetch(fetchA, key: 'a');
    await cache.getOrFetch(fetchB, key: 'b');

    cache.invalidate();

    await cache.getOrFetch(fetchA, key: 'a');
    await cache.getOrFetch(fetchB, key: 'b');

    expect(aCount, 2);
    expect(bCount, 2);
  });

  test('a throwing fetch propagates the error and caches nothing', () async {
    var callCount = 0;

    Future<String> throwingFetch() async {
      callCount++;

      throw StateError('boom');
    }

    await expectLater(
      () => cache.getOrFetch(throwingFetch, key: 'key'),
      throwsA(isA<StateError>()),
    );

    Future<String> succeedingFetch() async {
      callCount++;

      return 'value';
    }

    final result = await cache.getOrFetch(succeedingFetch, key: 'key');

    expect(result, 'value');
    expect(callCount, 2);
  });

  test('caches a null result', () async {
    var callCount = 0;

    Future<String?> fetch() async {
      callCount++;

      return null;
    }

    expect(await cache.getOrFetch(fetch, key: 'key'), isNull);
    expect(await cache.getOrFetch(fetch, key: 'key'), isNull);
    expect(callCount, 1);
  });

  test('concurrent calls for one key share one fetch', () async {
    var callCount = 0;
    final gate = Completer<String>();

    Future<String> fetch() {
      callCount++;

      return gate.future;
    }

    final first = cache.getOrFetch(fetch, key: 'key');
    final second = cache.getOrFetch(fetch, key: 'key');
    gate.complete('value');

    expect(await Future.wait([first, second]), ['value', 'value']);
    expect(callCount, 1);
  });

  test('invalidate during a fetch keeps its result out of the cache', () async {
    var callCount = 0;
    final stale = Completer<String>();

    Future<String> fetch() {
      callCount++;

      return callCount == 1 ? stale.future : Future.value('fresh');
    }

    final inFlight = cache.getOrFetch(fetch, key: 'key');
    cache.invalidate('key');
    stale.complete('stale');

    expect(await inFlight, 'stale');
    expect(await cache.getOrFetch(fetch, key: 'key'), 'fresh');
    expect(callCount, 2);
  });
}
