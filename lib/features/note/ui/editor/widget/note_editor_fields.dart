import 'package:flutter/material.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/widget/note_editor_field_view.dart';

// Lays out whatever fields the kind asked for, in its order.
class NoteEditorFields extends StatelessWidget {
  const NoteEditorFields({
    required this.fields,
    this.issueFor,
    this.onEdited,
    super.key,
  });

  final List<NoteEditorField> fields;
  final String? Function(String fieldName)? issueFor;
  final VoidCallback? onEdited;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, field) in fields.indexed) ...[
          if (index > 0) ...[const SizedBox(height: 16)],
          NoteEditorFieldView(
            field: field,
            issueFor: issueFor,
            onEdited: onEdited,
          ),
        ],
      ],
    );
  }
}
