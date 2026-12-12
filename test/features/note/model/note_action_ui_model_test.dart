import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/features/note/ui/details/model/note_action_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';

import 'note_mock_models.dart';

void main() {
  group('NoteActionUiModel.from', () {
    for (final language in ['en', 'ru']) {
      test('gives every action its own non-empty label in $language', () async {
        final localizer = await Localizer.load(Locale(language));

        final labels = NoteAction.values
            .map((action) => NoteActionUiModel.from(action, localizer).label)
            .toList();

        expect(labels, everyElement(isNotEmpty));
        expect(labels.toSet(), hasLength(NoteAction.values.length));
      });
    }

    test('only delete is danger and asks for confirmation', () async {
      final localizer = await Localizer.load(const Locale('en'));

      for (final action in NoteAction.values) {
        final actionUi = NoteActionUiModel.from(action, localizer);
        final isDelete = action == NoteAction.delete;

        expect(actionUi.action, action);
        expect(actionUi.isDanger, isDelete, reason: '$action');
        expect(actionUi.needsConfirmation, isDelete, reason: '$action');
      }
    });
  });

  group('NoteActionUiModel.toEvent', () {
    final note = NoteMockModels.task;
    final events = <NoteAction, NoteDetailsEvent>{
      NoteAction.complete: NoteDetailsEvent.completionChanged(
        note.id,
        isDone: true,
      ),
      NoteAction.reopen: NoteDetailsEvent.completionChanged(
        note.id,
        isDone: false,
      ),
      NoteAction.refreshPreview: NoteDetailsEvent.previewRefreshed(note.id),
      NoteAction.delete: NoteDetailsEvent.deleted(note.id),
    };

    events.forEach(
      (action, event) => test('$action sends $event', () async {
        final localizer = await Localizer.load(const Locale('en'));

        expect(NoteActionUiModel.from(action, localizer).toEvent(note), event);
      }),
    );
  });
}
