import 'dart:convert';

import 'package:request_logger/capture/request_log_value_converter.dart';

/// Turns any Dio body into a JSON-safe value (map, list, text, number, bool or a `<...>` description).
///
/// Never throws and never returns empty text for a non-empty body: whatever cannot be shown says so.
/// Runs before redaction, so JSON text arrives as a tree whose field names can be hidden.
class RequestLogBodyNormalizer {
  const RequestLogBodyNormalizer({
    this.maxTextLength = defaultMaxTextLength,
    this.maxDepth = defaultMaxDepth,
  });

  /// Bounds the memory of one stored body; a bigger one is kept as truncated JSON text.
  static const defaultMaxTextLength = 512 * 1024;
  static const defaultMaxDepth = 32;

  final int maxTextLength;
  final int maxDepth;

  Object? normalize(Object? data, {String? contentType, int? contentLength}) {
    try {
      return switch (data) {
        String() => _text(data),
        Stream() => _stream(
          data,
          contentType: contentType,
          contentLength: contentLength,
        ),
        _ => _converter.convert(data),
      };
    } catch (_) {
      return '<${data.runtimeType}: not representable>';
    }
  }

  /// Cuts text, or a map or list as its JSON text, longer than [maxTextLength].
  ///
  /// Runs after redaction: cut JSON text can no longer be parsed to hide its fields.
  Object? truncate(Object? value) {
    try {
      final text = switch (value) {
        String() => value,
        Map() || List() => jsonEncode(value),
        _ => null,
      };

      if (text == null || text.length <= maxTextLength) {
        return value;
      }

      return '${text.substring(0, maxTextLength)}… '
          '<truncated, ${text.length} characters in total>';
    } catch (_) {
      return value;
    }
  }

  RequestLogValueConverter get _converter =>
      RequestLogValueConverter(maxDepth: maxDepth);

  Object? _text(String text) {
    final trimmed = text.trimLeft();

    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
      return text;
    }

    try {
      return _converter.convert(jsonDecode(text));
    } on FormatException {
      return text;
    }
  }

  String _stream(
    Stream<Object?> data, {
    String? contentType,
    int? contentLength,
  }) {
    final parts = [
      '${data.runtimeType}',
      ?contentType,
      if (contentLength != null) ...['$contentLength bytes'],
    ];

    return '<${parts.join(', ')}>';
  }
}
