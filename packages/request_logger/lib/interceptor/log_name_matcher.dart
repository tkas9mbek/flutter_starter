/// Decides whether a header or field name is hidden: an exact name, a suffix
/// or a fragment anywhere, compared lower-case without `-`, `_` and spaces.
final class LogNameMatcher {
  LogNameMatcher({
    required Iterable<String> exact,
    required Iterable<String> suffixes,
    Iterable<String> fragments = const [],
  }) : _exact = exact.map(_normalize).toSet(),
       _suffixes = suffixes.map(_normalize).toSet(),
       _fragments = fragments.map(_normalize).toSet();

  static final _separators = RegExp(r'[-_\s]');

  final Set<String> _exact;
  final Set<String> _suffixes;
  final Set<String> _fragments;

  bool hides(String name) {
    final key = _normalize(name);

    return _exact.contains(key) ||
        _suffixes.any(key.endsWith) ||
        _fragments.any(key.contains);
  }

  static String _normalize(String name) =>
      name.toLowerCase().replaceAll(_separators, '');
}
