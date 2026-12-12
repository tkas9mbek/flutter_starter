import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_ui_model.dart';
import 'package:starter/features/note/ui/editor/model/note_issue_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';

void main() {
  late Localizer localizer;

  setUpAll(() async => localizer = await Localizer.load(const Locale('en')));

  NoteEditorUiModel editorFor(NoteKind kind) =>
      NoteEditorUiModel.from(kind, localizer);

  group('NoteEditorUiModel.fields', () {
    final kindFields = <NoteKind, List<NoteEditorField>>{
      NoteKind.task: [NoteEditorField.dueDate],
      NoteKind.event: [
        NoteEditorField.date,
        NoteEditorField.startTime,
        NoteEditorField.endTime,
        NoteEditorField.location,
      ],
      NoteKind.memory: [
        NoteEditorField.happenedOn,
        NoteEditorField.attachments,
      ],
      NoteKind.checklist: [NoteEditorField.items],
      NoteKind.link: [NoteEditorField.url],
    };

    for (final kind in NoteKind.values) {
      test('$kind: title first, its own fields, text last', () {
        final editor = editorFor(kind);

        expect(editor.fields, [
          NoteEditorField.title,
          ...kindFields[kind]!,
          NoteEditorField.text,
        ]);
        expect(editor.title, isNotEmpty);
      });
    }

    test(
      'every kind has its own screen title',
      () => expect(
        NoteKind.values.map((kind) => editorFor(kind).title).toSet(),
        hasLength(NoteKind.values.length),
      ),
    );
  });

  group('NoteEditorUiModel.toRequest', () {
    final day = DateTime(2025, 1, 20);

    final cases = <String, (NoteKind, NoteEditorForm, NoteCreateRequest)>{
      'a task passes a missing due date through': (
        NoteKind.task,
        const NoteEditorForm(title: 'Call mom', text: 'Sunday'),
        const NoteCreateRequest.task(title: 'Call mom', text: 'Sunday'),
      ),
      'a task keeps its due date': (
        NoteKind.task,
        NoteEditorForm(title: 'Pay rent', dueDate: day),
        NoteCreateRequest.task(title: 'Pay rent', dueDate: day),
      ),
      'an event joins the date with both times': (
        NoteKind.event,
        NoteEditorForm(
          title: 'Standup',
          date: day,
          startTime: const TimeOfDay(hour: 9, minute: 15),
          endTime: const TimeOfDay(hour: 9, minute: 45),
          location: 'Room 4',
        ),
        NoteCreateRequest.event(
          title: 'Standup',
          startsAt: DateTime(2025, 1, 20, 9, 15),
          endsAt: DateTime(2025, 1, 20, 9, 45),
          location: 'Room 4',
        ),
      ),
      'an event without a location sends none': (
        NoteKind.event,
        NoteEditorForm(
          title: 'Lunch',
          date: day,
          startTime: const TimeOfDay(hour: 12, minute: 0),
          endTime: const TimeOfDay(hour: 13, minute: 0),
        ),
        NoteCreateRequest.event(
          title: 'Lunch',
          startsAt: DateTime(2025, 1, 20, 12),
          endsAt: DateTime(2025, 1, 20, 13),
        ),
      ),
      'a memory carries the attachment ids': (
        NoteKind.memory,
        NoteEditorForm(title: 'Snow', happenedOn: day),
        NoteCreateRequest.memory(
          title: 'Snow',
          happenedOn: day,
          attachmentIds: const ['a1'],
        ),
      ),
      'a checklist splits lines, trims them and drops blanks': (
        NoteKind.checklist,
        const NoteEditorForm(title: 'Groceries', items: ' Milk \n\n  \nBread'),
        const NoteCreateRequest.checklist(
          title: 'Groceries',
          items: ['Milk', 'Bread'],
        ),
      ),
      'a link trims the URL': (
        NoteKind.link,
        const NoteEditorForm(title: 'Docs', url: '  https://dart.dev  '),
        const NoteCreateRequest.link(title: 'Docs', url: 'https://dart.dev'),
      ),
    };

    cases.forEach(
      (name, testCase) => test(name, () {
        final (kind, form, expected) = testCase;

        // Only a memory uses the attachment ids; every other kind drops them.
        expect(
          editorFor(kind).toRequest(form, attachmentIds: const ['a1']),
          expected,
        );
      }),
    );

    test('a checklist of blank lines becomes the checklistEmpty issue', () {
      final request = editorFor(
        NoteKind.checklist,
      ).toRequest(const NoteEditorForm(title: 'Empty', items: ' \n \n'));

      expect(request.issues, [NoteIssue.checklistEmpty]);
    });
  });

  test('NoteEditorForm.fromForm trims the shared text and leaves absent fields '
      'empty', () {
    final form = NoteEditorForm.fromForm({
      NoteEditorForm.titleField: '  Title  ',
      NoteEditorForm.textField: null,
    });

    expect(form.title, 'Title');
    expect(form.text, isEmpty);
    expect(form.dueDate, isNull);
    expect(form.startsAt, isNull);
  });

  group('NoteIssueUiModel.from', () {
    for (final language in ['en', 'ru']) {
      for (final issue in NoteIssue.values) {
        test('$issue has a known field and a message in $language', () async {
          final issueUi = NoteIssueUiModel.from(
            issue,
            await Localizer.load(Locale(language)),
          );

          expect(NoteEditorForm.fieldNames, contains(issueUi.fieldName));
          expect(issueUi.message, isNotEmpty);
        });
      }
    }
  });
}
