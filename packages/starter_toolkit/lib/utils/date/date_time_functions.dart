import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:starter_toolkit/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_extension.dart';

/// Fixed lower bound, 1 January 2023 (e.g. a date picker's first date).
DateTime get appEpoch => DateTime(2023, 1, 1);

/// The current moment (date and time).
DateTime get today => DateTime.now();

/// 365 days from now (e.g. a date picker's last date).
DateTime get futureMaxDate => today.add(const Duration(days: 365));

/// Midnight on Monday of the current week.
DateTime get monday {
  final now = DateTime.now();

  return DateTime(now.year, now.month, now.day - (now.weekday - 1));
}

/// Midnight on Sunday of the current week.
DateTime get sunday {
  final now = DateTime.now();

  return DateTime(
    now.year,
    now.month,
    now.day + (DateTime.daysPerWeek - now.weekday),
  );
}

/// Upper-case short weekday name for [day] days after this week's Monday (0 = `MON`).
String getShortenedDayByIndex(int day) {
  final date = DateTime(monday.year, monday.month, monday.day + day);

  return getShortenedDayOfWeek(date);
}

/// Upper-case short weekday name of [date] (`MON`).
String getShortenedDayOfWeek(DateTime date) {
  final formatter = DateFormat.E();

  return formatter.format(date).toUpperCase();
}

/// Full weekday name of [date] (`Monday`).
String getFullDayOfWeek(DateTime date) {
  final formatter = DateFormat.EEEE();

  return formatter.format(date);
}

/// Full weekday name for [day] days after this week's Monday (0 = `Monday`).
String getFullDayByIndex(int day) =>
    getFullDayOfWeek(DateTime(monday.year, monday.month, monday.day + day));

/// Capitalized standalone name of the current month in [explicitLocale] or the context locale.
String getCurrentMonth(BuildContext context, [String? explicitLocale]) {
  final locale = explicitLocale ?? Localizations.localeOf(context).languageCode;
  final formatter = DateFormat.MMMM(locale);
  final month = formatter.format(DateTime.now());

  if (month.isEmpty) {
    return month;
  }

  return month[0].toUpperCase() + month.substring(1);
}

/// `HH:mm-HH:mm` for [start] and [end].
String getFormattedTimeRange(DateTime start, DateTime end) =>
    '${DateFormat.Hm().format(start)}-${DateFormat.Hm().format(end)}';

/// `dd.MM.yyyy - dd.MM.yyyy` for two ISO-8601 date strings.
String getFormattedDateRange(String startDate, String endDate) =>
    '${DateFormat('dd.MM.yyyy').format(DateTime.parse(startDate))} - '
    '${DateFormat('dd.MM.yyyy').format(DateTime.parse(endDate))}';

/// Lower-case standalone month name of [date] in [explicitLocale] or the context locale.
String getFormattedMonth(
  DateTime date,
  BuildContext context, [
  String? explicitLocale,
]) {
  final locale = explicitLocale ?? Localizations.localeOf(context).languageCode;
  final formatter = DateFormat.MMMM(locale);
  final month = formatter.format(date);

  if (month.isEmpty) {
    return month;
  }

  return month[0].toLowerCase() + month.substring(1);
}

/// [date] as day, month name and year in the context locale (`5 January 2026`, `5 января 2026`).
String getTextualDayMonthYear(DateTime date, BuildContext context) =>
    DateFormat(
      'd MMMM y',
      Localizations.localeOf(context).languageCode,
    ).format(date);

/// The localized "Today" or "Yesterday" label for those days, otherwise `d MMMM` in the context locale.
String getLocalizedDateLabel(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final dateWithoutTime = date.onlyDay;

  return switch (dateWithoutTime) {
    final d when d == today => ToolkitLocalizer.of(context).today,
    final d when d == yesterday => ToolkitLocalizer.of(context).yesterday,
    _ => DateFormat(
      'd MMMM',
      Localizations.localeOf(context).languageCode,
    ).format(dateWithoutTime),
  };
}
