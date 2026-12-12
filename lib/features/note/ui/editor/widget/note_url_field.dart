import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/ui/editor/bloc/link_preview_bloc.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/widget/link_preview_card.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/form/app_form.dart';
import 'package:starter_uikit/widgets/form/app_text_field.dart';

// The URL input plus its preview; the preview is fetched when the field
// loses focus, not on every keystroke.
class NoteUrlField extends StatefulWidget {
  const NoteUrlField({this.validators, this.onChanged, super.key});

  final List<String? Function(String?)>? validators;
  final ValueChanged<String?>? onChanged;

  @override
  State<NoteUrlField> createState() => _NoteUrlFieldState();
}

class _NoteUrlFieldState extends State<NoteUrlField> {
  final focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    focusNode.addListener(onFocusChanged);
  }

  void onFocusChanged() {
    if (!focusNode.hasFocus) {
      requestPreview();
    }
  }

  void requestPreview() {
    final url = AppForm.maybeOf(
      context,
    )?.fieldValue<String>(NoteEditorForm.urlField);
    context.read<LinkPreviewBloc>().add(LinkPreviewEvent.requested(url ?? ''));
  }

  @override
  void dispose() {
    focusNode
      ..removeListener(onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          name: NoteEditorForm.urlField,
          label: localizer.noteUrl,
          hint: localizer.noteUrlHint,
          keyboardType: TextInputType.url,
          focusNode: focusNode,
          required: true,
          validators: widget.validators,
          onChanged: widget.onChanged,
        ),
        BlocBuilder<LinkPreviewBloc, LinkPreviewState>(
          builder: (context, state) =>
              LinkPreviewCard(state: state, onRetry: requestPreview),
        ),
      ],
    );
  }
}
