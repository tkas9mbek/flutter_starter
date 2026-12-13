import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/note_editor_bloc.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_ui_model.dart';
import 'package:starter/features/note/ui/editor/model/note_issue_ui_model.dart';
import 'package:starter/features/note/ui/editor/widget/note_editor_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/form/app_form.dart';
import 'package:starter_uikit/widgets/misc/unfocus_area.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

@RoutePage()
class NoteEditorScreen extends StatelessWidget {
  const NoteEditorScreen({required this.kind, super.key});

  final NoteKind kind;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<NoteEditorBloc>()),
        BlocProvider(create: (context) => getIt<LinkPreviewBloc>()),
        BlocProvider(create: (context) => getIt<NoteAttachmentsBloc>()),
      ],
      child: _NoteEditorView(kind: kind),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.kind});

  final NoteKind kind;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final formKey = GlobalKey<AppFormState>();

  // Messages of the last rejected request, by field name. Field validators
  // read them; any edit clears them, so a fixed field stops showing red.
  final issueMessages = <String, String>{};

  String? issueFor(String fieldName) => issueMessages[fieldName];

  void clearIssues() => issueMessages.clear();

  void onSubmitted(NoteEditorUiModel editor) {
    clearIssues();
    final form = formKey.currentState!;
    if (!form.saveAndValidate()) {
      return;
    }

    final request = editor.toRequest(
      NoteEditorForm.fromForm(form.value),
      attachmentIds: context.read<NoteAttachmentsBloc>().state.attachmentIds,
    );
    context.read<NoteEditorBloc>().add(NoteEditorEvent.submitted(request));
  }

  void onIssues(List<NoteIssue> issues) {
    final localizer = Localizer.of(context);
    final form = formKey.currentState!;
    final issueUis = issues.map(
      (issue) => NoteIssueUiModel.from(issue, localizer),
    );

    issueMessages
      ..clear()
      ..addEntries(
        issueUis.map((issueUi) => MapEntry(issueUi.fieldName, issueUi.message)),
      );
    form.saveAndValidate();

    // An issue on a field this kind does not show still needs to be seen.
    for (final issueUi in issueUis) {
      if (!form.fields.containsKey(issueUi.fieldName)) {
        NotificationSnackBar.show(
          context,
          NotificationSnackBar.error(text: issueUi.message),
        );
      }
    }
  }

  void onStateChanged(BuildContext context, NoteEditorState state) {
    switch (state) {
      case InvalidNoteEditorState(:final issues):
        onIssues(issues);
      case FailureNoteEditorState(:final exception):
        NotificationSnackBar.showExceptionMessage(
          context,
          exception: exception,
        );
      case SuccessNoteEditorState():
        NotificationSnackBar.show(
          context,
          NotificationSnackBar.success(text: Localizer.of(context).noteSaved),
        );
        unawaited(context.router.maybePop());
      case InitialNoteEditorState() || LoadingNoteEditorState():
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final editor = NoteEditorUiModel.from(widget.kind, localizer);

    return BlocConsumer<NoteEditorBloc, NoteEditorState>(
      listener: onStateChanged,
      builder: (context, state) => AppForm(
        key: formKey,
        child: UnfocusArea(
          child: Scaffold(
            appBar: TitleAppBar(
              title: editor.title,
              actions: const [
                TeachingButton(screen: TeachingScreen.noteEditor),
              ],
            ),
            body: NoteEditorBody(
              fields: editor.fields,
              loading: state.isLoading,
              issueFor: issueFor,
              onEdited: clearIssues,
              onSubmitted: () => onSubmitted(editor),
            ),
          ),
        ),
      ),
    );
  }
}
