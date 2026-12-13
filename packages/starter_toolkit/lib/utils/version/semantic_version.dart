import 'dart:math';

/// Parses and compares dotted numeric versions such as `1.4.2`, numerically and left to right.
/// A `+build` or `-pre` suffix is ignored; non-numeric or missing segments count as `0` (`1.2` == `1.2.0` == `1.2+7`).
class SemanticVersion implements Comparable<SemanticVersion> {
  const SemanticVersion(this.segments);

  factory SemanticVersion.parse(String value) {
    final segments = value
        .trim()
        .split(_suffix)
        .first
        .split('.')
        .map((segment) => int.tryParse(segment.trim()) ?? 0)
        .toList(growable: false);

    return SemanticVersion(segments);
  }

  static final _suffix = RegExp('[-+]');

  final List<int> segments;

  /// Whether this version is strictly older than [other].
  bool isBelow(SemanticVersion other) => compareTo(other) < 0;

  /// Whether this version is the same as or newer than [other].
  bool isAtLeast(SemanticVersion other) => compareTo(other) >= 0;

  @override
  int compareTo(SemanticVersion other) {
    final length = max(segments.length, other.segments.length);

    for (var index = 0; index < length; index++) {
      final left = index < segments.length ? segments[index] : 0;
      final right = index < other.segments.length ? other.segments[index] : 0;

      if (left != right) {
        return left.compareTo(right);
      }
    }

    return 0;
  }
}
