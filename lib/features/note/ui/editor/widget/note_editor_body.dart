import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/widget/note_editor_fields.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/button/app_elevated_button.dart';
import 'package:starter_uikit/widgets/size/safe_vertical_box.dart';

// The scrolling fields with the save button pinned below them.
class NoteEditorBody extends StatelessWidget {
  const NoteEditorBody({
    required this.fields,
    required this.onSubmitted,
    this.loading = false,
    this.issueFor,
    this.onEdited,
    super.key,
  });

  final List<NoteEditorField> fields;
  final VoidCallback onSubmitted;
  final bool loading;
  final String? Function(String fieldName)? issueFor;
  final VoidCallback? onEdited;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: NoteEditorFields(
              fields: fields,
              issueFor: issueFor,
              onEdited: onEdited,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          // Saving waits for running uploads: their ids are not known yet.
          child: BlocSelector<NoteAttachmentsBloc, NoteAttachmentsState, bool>(
            selector: (attachments) => attachments.isBusy,
            builder: (context, uploading) => AppElevatedButton.big(
              context: context,
              text: Localizer.of(context).create,
              loading: loading,
              enabled: !uploading,
              onPressed: onSubmitted,
            ),
          ),
        ),
        const SafeVerticalBox(bottom: true, height: 16),
      ],
    );
  }
}
