import 'package:flutter/material.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/model/note_attachment_kind_ui_model.dart';
import 'package:starter/features/note/ui/editor/model/note_issue_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/utils/mappers/exception_ui_mapper.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/app_tap_area.dart';

// One picked file; the only switch on its upload status. A failed upload
// retries on tap; any finished row can be removed.
class NoteAttachmentTile extends StatelessWidget {
  const NoteAttachmentTile({
    required this.upload,
    this.onRetry,
    this.onRemove,
    super.key,
  });

  final NoteAttachmentUpload upload;
  final VoidCallback? onRetry;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;
    final file = upload.file;
    final kindUi = NoteAttachmentKindUiModel.from(file.kind, localizer);
    final summary = kindUi.summary(file.sizeBytes, localizer);
    final removeButton = AppTapArea(
      onTap: onRemove,
      semanticLabel: localizer.noteAttachmentRemove(file.name),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SvgIcon(
          UiSvgIcons.closeMark,
          size: 20,
          color: theme.textSecondary,
        ),
      ),
    );

    return switch (upload.status) {
      UploadingNoteAttachmentStatus(:final progress) => AppListTile(
        icon: kindUi.icon,
        title: file.name,
        subtitle: summary,
        value: localizer.noteAttachmentUploading((progress * 100).round()),
        loading: true,
      ),
      DoneNoteAttachmentStatus() => AppListTile(
        icon: kindUi.icon,
        title: file.name,
        subtitle: summary,
        trailing: removeButton,
      ),
      FailedNoteAttachmentStatus(:final exception) => AppListTile(
        icon: kindUi.icon,
        title: file.name,
        subtitle: ExceptionUiMapper(context).map(exception).snackbarDescription,
        value: localizer.noteAttachmentRetry,
        trailing: removeButton,
        danger: true,
        onTap: onRetry,
      ),
      RejectedNoteAttachmentStatus(:final issue) => AppListTile(
        icon: kindUi.icon,
        title: file.name,
        subtitle: NoteIssueUiModel.from(issue, localizer).message,
        trailing: removeButton,
        danger: true,
      ),
    };
  }
}
