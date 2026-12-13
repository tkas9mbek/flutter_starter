import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// `fromJson` / `toJson` converters for primitive JSON values.
class PrimitiveTypeConverters {
  /// Any JSON value as its string form.
  static String stringFromJson(dynamic json) => json.toString();

  /// A `RRGGBB` or `AARRGGBB` hex string, with or without `#`, as a [Color].
  static Color colorFromJson(String json) {
    final buffer = StringBuffer();

    // Prepend opaque alpha when the hex string is `RRGGBB` / `#RRGGBB` (no alpha channel).
    if (json.length == 6 || json.length == 7) {
      buffer.write('ff');
    }

    buffer.write(json.replaceFirst('#', ''));

    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// A [Color] as an `aarrggbb` hex string.
  static String colorToJson(Color color) {
    final buffer = StringBuffer()
      ..write(color.toARGB32().toRadixString(16).padLeft(8, '0'));

    return buffer.toString();
  }

  /// A number or numeric string as an [int]; null and an unparsable string give null, other types throw.
  static int? nullableIntFromJson(dynamic json) {
    if (json == null) {
      return null;
    } else if (json is num) {
      return json.toInt();
    } else if (json is String) {
      return int.tryParse(json);
    } else {
      throw Exception('Invalid type');
    }
  }

  /// A number or numeric string as an [int]; other types throw.
  static int intFromJson(dynamic json) {
    if (json is num) {
      return json.toInt();
    } else if (json is String) {
      return int.parse(json);
    } else {
      throw Exception('Invalid type');
    }
  }

  /// A number or numeric string as a [double]; null and an unparsable string give null, other types throw.
  static double? nullableDoubleFromJson(dynamic json) {
    if (json == null) {
      return null;
    } else if (json is num) {
      return json.toDouble();
    } else if (json is String) {
      return double.tryParse(json);
    } else {
      throw Exception('Invalid type');
    }
  }

  /// `true`, `1`, `"1"` and `"true"` (any case) are true; anything else is false.
  static bool boolFromJson(dynamic json) {
    if (json is bool) {
      return json;
    } else if (json is num) {
      return json.toInt() == 1;
    } else if (json is String) {
      return json == '1' || json.toLowerCase() == 'true';
    } else {
      return false;
    }
  }

  /// A date as `yyyy-MM-dd`.
  static String dateToDashedString(DateTime date) {
    final format = DateFormat('yyyy-MM-dd');

    return format.format(date);
  }

  /// A date as `yyyy-MM-dd`; null stays null.
  static String? nullableDateToDashedString(DateTime? date) {
    if (date == null) {
      return null;
    }

    final format = DateFormat('yyyy-MM-dd');

    return format.format(date);
  }
}
