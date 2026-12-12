import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_rules.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/l10n/generated/l10n.dart';

// Where a domain issue shows up on the editor and what it says there; the
// domain stays free of field names and Localizer.
class NoteIssueUiModel {
  const NoteIssueUiModel({required this.fieldName, required this.message});

  factory NoteIssueUiModel.from(NoteIssue issue, Localizer localizer) =>
      switch (issue) {
        NoteIssue.endNotAfterStart => NoteIssueUiModel(
          fieldName: NoteEditorForm.endTimeField,
          message: localizer.noteIssueEndNotAfterStart,
        ),
        NoteIssue.memoryEmpty => NoteIssueUiModel(
          fieldName: NoteEditorForm.textField,
          message: localizer.noteIssueMemoryEmpty,
        ),
        NoteIssue.tooManyAttachments => NoteIssueUiModel(
          fieldName: NoteEditorForm.attachmentsField,
          message: localizer.noteIssueTooManyAttachments(
            NoteRules.maxAttachments,
          ),
        ),
        NoteIssue.attachmentTooLarge => NoteIssueUiModel(
          fieldName: NoteEditorForm.attachmentsField,
          message: localizer.noteIssueAttachmentTooLarge,
        ),
        NoteIssue.checklistEmpty => NoteIssueUiModel(
          fieldName: NoteEditorForm.itemsField,
          message: localizer.noteIssueChecklistEmpty,
        ),
        NoteIssue.tooManyItems => NoteIssueUiModel(
          fieldName: NoteEditorForm.itemsField,
          message: localizer.noteIssueTooManyItems(NoteRules.maxItems),
        ),
        NoteIssue.urlInvalid => NoteIssueUiModel(
          fieldName: NoteEditorForm.urlField,
          message: localizer.noteIssueUrlInvalid,
        ),
      };

  // A key of NoteEditorForm.fieldNames.
  final String fieldName;
  final String message;
}
