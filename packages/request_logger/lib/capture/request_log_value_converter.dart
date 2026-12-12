import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Converts any Dart value into a JSON-safe tree; what JSON cannot hold becomes text or a `<...>` description.
final class RequestLogValueConverter {
  const RequestLogValueConverter({required this.maxDepth});

  static const formFieldsKey = 'fields';
  static const formFilesKey = 'files';

  /// Guards against cyclic or absurdly deep maps and lists.
  final int maxDepth;

  Object? convert(Object? value, [int depth = 0]) {
    if (depth > maxDepth) {
      return '<nested deeper than $maxDepth levels>';
    }

    return switch (value) {
      null || bool() || int() || String() => value,
      double() => value.isFinite ? value : '$value',
      DateTime() => value.toIso8601String(),
      Enum() => value.name,
      Uri() || Duration() || BigInt() => '$value',
      TypedData() => '<${value.lengthInBytes} bytes binary>',
      FormData() => _formData(value),
      Map() => {
        for (final MapEntry(:key, value: item) in value.entries)
          '$key': convert(item, depth + 1),
      },
      Iterable() => value.map((item) => convert(item, depth + 1)).toList(),
      _ => _object(value, depth),
    };
  }

  /// Fields keep their names so redaction can hide them; files are described, never read.
  Map<String, Object?> _formData(FormData form) {
    final fields = <String, Object>{};

    for (final MapEntry(:key, :value) in form.fields) {
      fields[key] = switch (fields[key]) {
        null => value,
        final List<Object> repeated => [...repeated, value],
        final Object first => [first, value],
      };
    }

    return {
      formFieldsKey: fields,
      formFilesKey: [
        for (final MapEntry(:key, value: file) in form.files) ...[
          {
            'key': key,
            'filename': ?file.filename,
            'contentType': ?file.contentType?.toString(),
            'length': file.length,
          },
        ],
      ],
    };
  }

  /// A model with `toJson()` goes through JSON; anything else through `toString()`.
  Object? _object(Object value, int depth) {
    try {
      return convert(jsonDecode(jsonEncode(value)), depth + 1);
    } catch (_) {
      return describe(value);
    }
  }

  /// `toString()` unless it is the useless default `Instance of 'X'` or throws.
  static String describe(Object value) {
    try {
      final text = value.toString();

      if (text.isNotEmpty && !text.startsWith('Instance of ')) {
        return text;
      }
    } catch (_) {
      // A throwing toString() falls through to the type name like an opaque one.
    }

    return '<${value.runtimeType}: not representable>';
  }
}
