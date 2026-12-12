import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/ui/details/bloc/note_details_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';

// The one switch on NoteAction. `Note.actions` decides which actions a note
// offers; this decides how each looks and which event it sends.
sealed class NoteActionUiModel {
  const NoteActionUiModel({
    required this.action,
    required this.label,
    required this.icon,
  });

  factory NoteActionUiModel.from(NoteAction action, Localizer localizer) =>
      switch (action) {
        NoteAction.complete => _CompleteNoteActionUiModel(localizer),
        NoteAction.reopen => _ReopenNoteActionUiModel(localizer),
        NoteAction.refreshPreview => _RefreshPreviewNoteActionUiModel(
          localizer,
        ),
        NoteAction.delete => _DeleteNoteActionUiModel(localizer),
      };

  final NoteAction action;
  final String label;

  // Asset path from UiSvgIcons.
  final String icon;

  bool get isDanger => false;

  bool get needsConfirmation => false;

  NoteDetailsEvent toEvent(Note note);
}

final class _CompleteNoteActionUiModel extends NoteActionUiModel {
  _CompleteNoteActionUiModel(Localizer localizer)
    : super(
        action: NoteAction.complete,
        label: localizer.noteActionComplete,
        icon: UiSvgIcons.checkMark,
      );

  @override
  NoteDetailsEvent toEvent(Note note) =>
      NoteDetailsEvent.completionChanged(note.id, isDone: true);
}

final class _ReopenNoteActionUiModel extends NoteActionUiModel {
  _ReopenNoteActionUiModel(Localizer localizer)
    : super(
        action: NoteAction.reopen,
        label: localizer.noteActionReopen,
        icon: UiSvgIcons.refreshArrow,
      );

  @override
  NoteDetailsEvent toEvent(Note note) =>
      NoteDetailsEvent.completionChanged(note.id, isDone: false);
}

final class _RefreshPreviewNoteActionUiModel extends NoteActionUiModel {
  _RefreshPreviewNoteActionUiModel(Localizer localizer)
    : super(
        action: NoteAction.refreshPreview,
        label: localizer.noteActionRefreshPreview,
        icon: UiSvgIcons.globeLanguage,
      );

  @override
  NoteDetailsEvent toEvent(Note note) =>
      NoteDetailsEvent.previewRefreshed(note.id);
}

final class _DeleteNoteActionUiModel extends NoteActionUiModel {
  _DeleteNoteActionUiModel(Localizer localizer)
    : super(
        action: NoteAction.delete,
        label: localizer.noteActionDelete,
        icon: UiSvgIcons.trashDelete,
      );

  @override
  bool get isDanger => true;

  @override
  bool get needsConfirmation => true;

  @override
  NoteDetailsEvent toEvent(Note note) => NoteDetailsEvent.deleted(note.id);
}
