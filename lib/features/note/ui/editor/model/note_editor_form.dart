import 'package:flutter/material.dart';

// Every field any kind can show; a kind's absent fields stay null or empty.
class NoteEditorForm {
  const NoteEditorForm({
    required this.title,
    this.text = '',
    this.location = '',
    this.items = '',
    this.url = '',
    this.dueDate,
    this.date,
    this.startTime,
    this.endTime,
    this.happenedOn,
  });

  factory NoteEditorForm.fromForm(Map<String, dynamic> form) => NoteEditorForm(
    title: _text(form[titleField]),
    text: _text(form[textField]),
    dueDate: form[dueDateField] as DateTime?,
    date: form[dateField] as DateTime?,
    startTime: form[startTimeField] as TimeOfDay?,
    endTime: form[endTimeField] as TimeOfDay?,
    location: _text(form[locationField]),
    happenedOn: form[happenedOnField] as DateTime?,
    items: (form[itemsField] as String?) ?? '',
    url: (form[urlField] as String?) ?? '',
  );

  static const String titleField = 'title';
  static const String textField = 'text';
  static const String dueDateField = 'dueDate';
  static const String dateField = 'date';
  static const String startTimeField = 'startTime';
  static const String endTimeField = 'endTime';
  static const String locationField = 'location';
  static const String happenedOnField = 'happenedOn';
  static const String itemsField = 'items';
  static const String urlField = 'url';
  static const String attachmentsField = 'attachments';

  static const fieldNames = {
    titleField,
    textField,
    dueDateField,
    dateField,
    startTimeField,
    endTimeField,
    locationField,
    happenedOnField,
    itemsField,
    urlField,
    attachmentsField,
  };

  final String title;
  final String text;
  final DateTime? dueDate;
  final DateTime? date;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final String location;
  final DateTime? happenedOn;

  // Raw text, one checklist item per line; the checklist editor parses it.
  final String items;

  // Untrimmed; the link editor cleans it.
  final String url;

  DateTime? get startsAt => _combineWithDate(startTime);

  DateTime? get endsAt => _combineWithDate(endTime);

  DateTime? _combineWithDate(TimeOfDay? time) {
    final day = date;
    if (day == null || time == null) {
      return null;
    }

    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }
}

String _text(Object? value) => ((value as String?) ?? '').trim();
