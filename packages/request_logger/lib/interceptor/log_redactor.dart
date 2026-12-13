import 'dart:convert';

import 'package:request_logger/interceptor/log_name_matcher.dart';
import 'package:request_logger/interceptor/log_redaction.dart';
import 'package:request_logger/interceptor/log_value_masker.dart';

/// Applies a [LogRedaction] to headers, bodies, query fields and URLs before
/// a captured call reaches the [RequestLogStore], so secrets never sit in memory.
final class LogRedactor {
  LogRedactor(LogRedaction redaction)
    : _headers = LogNameMatcher(
        exact: redaction.hiddenHeaders,
        suffixes: redaction.hiddenSuffixes,
        fragments: redaction.hiddenFragments,
      ),
      _fields = LogNameMatcher(
        exact: redaction.hiddenFields,
        suffixes: redaction.hiddenSuffixes,
        fragments: redaction.hiddenFragments,
      ),
      _maskers = redaction.valueMaskers;

  static const _hidden = LogRedaction.hiddenValue;
  static final _formEncoded = RegExp(
    r'^[^=&\s]+=[^&\s]*(?:&[^=&\s]+=[^&\s]*)*$',
  );

  final LogNameMatcher _headers;
  final LogNameMatcher _fields;
  final List<LogValueMasker> _maskers;

  /// Joins multi-value headers with `, `; non-text values such as flags stay.
  Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) => {
    for (final MapEntry(:key, :value) in headers.entries)
      key: _headers.hides(key) ? _hidden : _headerValue(value),
  };

  Map<String, dynamic>? redactFields(Map<String, dynamic>? fields) =>
      fields == null ? null : _redactMap(fields);

  /// Walks maps and lists at any depth; JSON and form-urlencoded text is
  /// parsed so its fields are hidden too, and keeps its text form.
  dynamic redactBody(dynamic value) => switch (value) {
    final Map<dynamic, dynamic> map => _redactMap(map),
    final List<dynamic> list => list.map(redactBody).toList(),
    final String text => _redactText(text),
    _ => value,
  };

  /// Hides user info and query values by field name, and masks the path.
  Uri redactUri(Uri uri) {
    final path = _mask(uri.path);
    final userInfo = uri.userInfo.isEmpty ? '' : _hidden;

    if (!uri.hasQuery) {
      return uri.replace(userInfo: userInfo, path: path);
    }

    return uri.replace(
      userInfo: userInfo,
      path: path,
      queryParameters: {
        for (final MapEntry(:key, :value) in uri.queryParametersAll.entries)
          key: value.map((item) => _fields.hides(key) ? _hidden : _mask(item)),
      },
    );
  }

  Map<String, dynamic> _redactMap(Map<dynamic, dynamic> map) => {
    for (final MapEntry(:key, :value) in map.entries)
      '$key': _fields.hides('$key') ? _hidden : redactBody(value),
  };

  String _redactText(String text) {
    final trimmed = text.trimLeft();

    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        return jsonEncode(redactBody(jsonDecode(text)));
      } on FormatException {
        return _mask(text);
      }
    }

    return _formEncoded.hasMatch(text) ? _redactForm(text) : _mask(text);
  }

  // Rewrites only hidden pairs, so the rest keeps its original encoding.
  String _redactForm(String text) => text
      .split('&')
      .map((pair) {
        final rawKey = pair.substring(0, pair.indexOf('='));
        // Uri.splitQueryString throws on a bad `%` escape; this path doesn't.
        final key =
            Uri(query: rawKey).queryParametersAll.keys.firstOrNull ?? rawKey;

        return _fields.hides(key) ? '$rawKey=$_hidden' : _mask(pair);
      })
      .join('&');

  dynamic _headerValue(dynamic value) => switch (value) {
    final Iterable<dynamic> values => _mask(values.join(', ')),
    final String text => _mask(text),
    _ => value,
  };

  String _mask(String text) =>
      _maskers.fold(text, (masked, masker) => masker.mask(masked));
}
