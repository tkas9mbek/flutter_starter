import 'package:intl/intl.dart';

/// Formats money amounts for display.
class MoneyConverters {
  /// Whole-number format with locale grouping and no currency symbol.
  static NumberFormat createNumberFormat() => NumberFormat('#,##0');

  /// Formats [amount] as a rounded whole number followed by [symbol] (`₽` by
  /// default); [showSign] prefixes a positive amount with `+`.
  static String amountToString(
    num amount, {
    bool showSymbol = true,
    bool showSign = false,
    String? symbol,
  }) {
    final number = createNumberFormat().format(amount);
    // The symbol is appended as text so pattern characters in it print as is.
    final formattedValue = showSymbol ? '$number ${symbol ?? '₽'}' : number;

    if (showSign && amount > 0) {
      return '+$formattedValue';
    }

    return formattedValue;
  }

  /// Formats [value] with up to two decimals and no trailing zeros; null gives an empty string.
  static String formatDouble(double? value) {
    if (value == null) {
      return '';
    }

    final formatter = NumberFormat()
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 2;

    return formatter.format(value);
  }
}
