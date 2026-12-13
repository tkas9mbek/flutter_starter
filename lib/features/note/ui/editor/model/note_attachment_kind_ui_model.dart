import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';

// How an attachment kind is previewed in a row: its label and icon. The one
// switch on NoteAttachmentKind in the UI; the add menu, the editor rows and
// the details rows read these fields.
class NoteAttachmentKindUiModel {
  const NoteAttachmentKindUiModel({required this.label, required this.icon});

  factory NoteAttachmentKindUiModel.from(
    NoteAttachmentKind kind,
    Localizer localizer,
  ) => switch (kind) {
    NoteAttachmentKind.photo => NoteAttachmentKindUiModel(
      label: localizer.noteAttachmentKindPhoto,
      icon: UiSvgIcons.eyeOpen,
    ),
    NoteAttachmentKind.video => NoteAttachmentKindUiModel(
      label: localizer.noteAttachmentKindVideo,
      icon: UiSvgIcons.clockTime,
    ),
    NoteAttachmentKind.file ||
    NoteAttachmentKind.unknown => NoteAttachmentKindUiModel(
      label: localizer.noteAttachmentKindFile,
      icon: UiSvgIcons.documentGlyph,
    ),
  };

  final String label;

  // Asset path from UiSvgIcons.
  final String icon;

  // "Photo · 2.4 MB": what a row says under the file name.
  String summary(int sizeBytes, Localizer localizer) =>
      '$label · ${localizer.noteAttachmentSize((sizeBytes / _megabyte).toStringAsFixed(1))}';
}

const _megabyte = 1024 * 1024;
