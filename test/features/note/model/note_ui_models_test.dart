import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/common/model/note_kind_ui_model.dart';
import 'package:starter/features/note/ui/feed/model/note_row_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';

import 'note_mock_models.dart';

void main() {
  group('NoteKindUiModel.from', () {
    for (final language in ['en', 'ru']) {
      test('gives every kind its own label and icon in $language', () async {
        final localizer = await Localizer.load(Locale(language));

        final kindUis = NoteKind.values
            .map((kind) => NoteKindUiModel.from(kind, localizer))
            .toList();

        expect(kindUis.map((kindUi) => kindUi.label), everyElement(isNotEmpty));
        expect(kindUis.map((kindUi) => kindUi.label).toSet(), hasLength(5));
        expect(kindUis.map((kindUi) => kindUi.icon).toSet(), hasLength(5));
      });
    }
  });

  group('NoteRowUiModel.from', () {
    // The task fixture is due 2025-01-20.
    final now = DateTime(2025, 1, 25);

    final cases = <String, (Note, NoteRowUiModel)>{
      'an overdue task': (
        NoteMockModels.task,
        NoteRowUiModel.task(
          isDone: false,
          isOverdue: true,
          dueDate: DateTime(2025, 1, 20),
        ),
      ),
      'a done task is never overdue': (
        NoteMockModels.task.copyWith(isDone: true),
        NoteRowUiModel.task(
          isDone: true,
          isOverdue: false,
          dueDate: DateTime(2025, 1, 20),
        ),
      ),
      'an event': (
        NoteMockModels.event,
        NoteRowUiModel.event(
          startsAt: NoteMockModels.event.startsAt,
          endsAt: NoteMockModels.event.endsAt,
          location: NoteMockModels.event.location,
        ),
      ),
      'a memory with one video': (
        NoteMockModels.memory,
        const NoteRowUiModel.memory(count: 1, hasVideo: true),
      ),
      'a checklist with 2 of 4 done': (
        NoteMockModels.checklist,
        const NoteRowUiModel.checklist(done: 2, total: 4),
      ),
      'a link shows its host without www': (
        NoteMockModels.link,
        const NoteRowUiModel.link(host: 'example.com'),
      ),
      'a link that does not parse shows the raw text': (
        NoteMockModels.link.copyWith(url: 'not a url'),
        const NoteRowUiModel.link(host: 'not a url'),
      ),
      'an unknown kind': (
        NoteMockModels.unknown,
        const NoteRowUiModel.unknown(),
      ),
    };

    cases.forEach(
      (name, testCase) => test(name, () {
        final (note, expected) = testCase;

        expect(NoteRowUiModel.from(note, now: now), expected);
      }),
    );
  });
}
