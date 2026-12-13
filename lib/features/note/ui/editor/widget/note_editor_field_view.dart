// ignore_for_file: class_size_warning — one exhaustive switch maps every editor field to its input

import 'package:flutter/material.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/widget/note_attachments_section.dart';
import 'package:starter/features/note/ui/editor/widget/note_url_field.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/form/app_date_picker_field.dart';
import 'package:starter_uikit/widgets/form/app_text_field.dart';
import 'package:starter_uikit/widgets/form/app_time_picker_field.dart';

// The one switch on NoteEditorField: which uikit input draws each field.
class NoteEditorFieldView extends StatelessWidget {
  const NoteEditorFieldView({
    required this.field,
    this.issueFor,
    this.onEdited,
    super.key,
  });

  final NoteEditorField field;

  // The message of a rejected request's issue on the named field, if any.
  final String? Function(String fieldName)? issueFor;
  final VoidCallback? onEdited;

  List<String? Function(T?)> _issue<T>(String fieldName) => [
    (_) => issueFor?.call(fieldName),
  ];

  void _edited(Object? _) => onEdited?.call();

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return switch (field) {
      NoteEditorField.title => AppTextField(
        name: NoteEditorForm.titleField,
        label: localizer.noteTitle,
        hint: localizer.noteTitleHint,
        required: true,
        validators: _issue(NoteEditorForm.titleField),
        onChanged: _edited,
      ),
      NoteEditorField.dueDate => AppDatePickerField(
        name: NoteEditorForm.dueDateField,
        label: localizer.noteDueDate,
        hint: localizer.noteDueDate,
        hasClearButton: true,
        validators: _issue(NoteEditorForm.dueDateField),
        onChanged: _edited,
      ),
      NoteEditorField.date => AppDatePickerField(
        name: NoteEditorForm.dateField,
        label: localizer.date,
        hint: localizer.date,
        required: true,
        validators: _issue(NoteEditorForm.dateField),
        onChanged: _edited,
      ),
      NoteEditorField.startTime => AppTimePickerField(
        name: NoteEditorForm.startTimeField,
        label: localizer.startTime,
        hint: localizer.startTime,
        required: true,
        validators: _issue(NoteEditorForm.startTimeField),
        onChanged: _edited,
      ),
      NoteEditorField.endTime => AppTimePickerField(
        name: NoteEditorForm.endTimeField,
        label: localizer.endTime,
        hint: localizer.endTime,
        required: true,
        validators: _issue(NoteEditorForm.endTimeField),
        onChanged: _edited,
      ),
      NoteEditorField.location => AppTextField(
        name: NoteEditorForm.locationField,
        label: localizer.noteLocation,
        hint: localizer.noteLocation,
        validators: _issue(NoteEditorForm.locationField),
        onChanged: _edited,
      ),
      NoteEditorField.happenedOn => AppDatePickerField(
        name: NoteEditorForm.happenedOnField,
        label: localizer.noteHappenedOn,
        hint: localizer.noteHappenedOn,
        required: true,
        validators: _issue(NoteEditorForm.happenedOnField),
        onChanged: _edited,
      ),
      NoteEditorField.items => AppTextField(
        name: NoteEditorForm.itemsField,
        label: localizer.noteChecklistItems,
        hint: localizer.noteChecklistItemsHint,
        keyboardType: TextInputType.multiline,
        minLines: 4,
        maxLines: 10,
        validators: _issue(NoteEditorForm.itemsField),
        onChanged: _edited,
      ),
      NoteEditorField.url => NoteUrlField(
        validators: _issue(NoteEditorForm.urlField),
        onChanged: _edited,
      ),
      NoteEditorField.attachments => const NoteAttachmentsSection(),
      NoteEditorField.text => AppTextField(
        name: NoteEditorForm.textField,
        label: localizer.noteText,
        hint: localizer.noteTextHint,
        minLines: 3,
        maxLines: 6,
        validators: _issue(NoteEditorForm.textField),
        onChanged: _edited,
      ),
    };
  }
}
