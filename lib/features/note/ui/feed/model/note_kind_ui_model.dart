import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';

// The one switch on NoteKind for its label and icon; the filter, the kind
// picker and the details header read these fields instead of switching.
class NoteKindUiModel {
  const NoteKindUiModel({required this.label, required this.icon});

  factory NoteKindUiModel.from(NoteKind kind, Localizer localizer) =>
      switch (kind) {
        NoteKind.task => NoteKindUiModel(
          label: localizer.noteKindTask,
          icon: UiSvgIcons.checkMark,
        ),
        NoteKind.event => NoteKindUiModel(
          label: localizer.noteKindEvent,
          icon: UiSvgIcons.calendarDates,
        ),
        NoteKind.memory => NoteKindUiModel(
          label: localizer.noteKindMemory,
          icon: UiSvgIcons.sunTheme,
        ),
        NoteKind.checklist => NoteKindUiModel(
          label: localizer.noteKindChecklist,
          icon: UiSvgIcons.tickMark,
        ),
        NoteKind.link => NoteKindUiModel(
          label: localizer.noteKindLink,
          icon: UiSvgIcons.globeLanguage,
        ),
      };

  final String label;

  // Asset path from UiSvgIcons.
  final String icon;
}
