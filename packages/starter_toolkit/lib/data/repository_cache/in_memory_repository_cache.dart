import 'package:starter_toolkit/data/repository_cache/repository_cache.dart';

/// In-memory [RepositoryCache], an app-wide singleton. An expired entry is refetched on read and every successful
/// write sweeps other expired ones, bounding memory without a leakable timer. Concurrent calls for one key share a
/// fetch; a fetch invalidated while running returns its value but does not store it.
class InMemoryRepositoryCache extends RepositoryCache {
  InMemoryRepositoryCache({
    this.defaultTtl = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// How long an entry lives when `getOrFetch` gets no `ttl`.
  final Duration defaultTtl;
  final DateTime Function() _clock;
  final Map<String, _CacheEntry> _cache = {};
  final Map<String, _InFlightFetch> _inFlight = {};

  @override
  Future<T> getOrFetch<T>(
    Future<T> Function() fetch, {
    required String key,
    Duration? ttl,
  }) async {
    final cached = _cache[key];
    if (cached != null && !cached.isExpiredAt(_clock())) {
      return cached.data as T;
    }

    final running = _inFlight[key];
    if (running != null) {
      return await running.fetch as T;
    }

    final future = fetch();
    final entry = _InFlightFetch(future);
    _inFlight[key] = entry;

    try {
      final data = await future;

      if (identical(_inFlight[key], entry)) {
        final now = _clock();
        _cache
          ..[key] = _CacheEntry(
            data: data,
            expiresAt: now.add(ttl ?? defaultTtl),
          )
          ..removeWhere((_, entry) => entry.isExpiredAt(now));
      }

      return data;
    } finally {
      if (identical(_inFlight[key], entry)) {
        _inFlight.remove(key);
      }
    }
  }

  @override
  void invalidate([String? key]) {
    if (key != null) {
      _cache.remove(key);
      _inFlight.remove(key);
    } else {
      _cache.clear();
      _inFlight.clear();
    }
  }
}

// Holds a running fetch by identity, so removing it from the map does not hand back an unawaited Future.
class _InFlightFetch {
  _InFlightFetch(this.fetch);

  final Future<Object?> fetch;
}

class _CacheEntry {
  const _CacheEntry({required this.data, required this.expiresAt});

  final Object? data;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt);
}
