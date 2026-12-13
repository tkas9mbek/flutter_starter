/// Calendar helpers on [DateTime]; day arithmetic goes through the calendar, so it holds across DST changes.
extension DateTimeHelpers on DateTime {
  /// Whether this falls on the current calendar day.
  bool get isToday => isSameDay(DateTime.now());

  /// Whether this falls on the calendar day after today.
  bool get isTomorrow {
    final now = DateTime.now();

    return isSameDay(DateTime(now.year, now.month, now.day + 1));
  }

  /// Whether [other] falls on the same calendar day; false for null.
  bool isSameDay(DateTime? other) => onlyDay == other?.onlyDay;

  /// Midnight at the start of this day.
  DateTime get startOfDay => DateTime(year, month, day);

  /// The time of day on a zero date, for comparing clock times.
  DateTime get onlyTime =>
      DateTime(0, 0, 0, hour, minute, second, millisecond, microsecond);

  /// The last microsecond of this day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999, 999);

  /// Midnight on the first day of this month.
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// The Monday of this week at the same time of day.
  DateTime get startOfWeek => DateTime(
    year,
    month,
    day - (weekday - 1),
    hour,
    minute,
    second,
    millisecond,
    microsecond,
  );

  /// This date at midnight; same as [startOfDay].
  DateTime get onlyDay => DateTime(year, month, day);
}
