import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_rules.dart';
import 'package:starter/features/note/ui/common/model/note_attachment_kind_ui_model.dart';
import 'package:starter/features/note/ui/editor/bloc/note_attachments_bloc.dart';
import 'package:starter/features/note/ui/editor/widget/note_attachment_tile.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/dialogs/bottom_sheet_screen.dart';
import 'package:starter_uikit/widgets/dialogs/dropdown_bottom_sheet.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

class NoteAttachmentsSection extends StatelessWidget {
  const NoteAttachmentsSection({super.key});

  Future<void> pickKind(
    BuildContext context,
    Set<NoteAttachmentKind> kinds,
  ) async {
    final localizer = Localizer.of(context);
    final kind = await BottomSheetScreen.show<NoteAttachmentKind>(
      context: context,
      builder: (context) => DropdownBottomSheet<NoteAttachmentKind>(
        title: localizer.noteAttachmentAdd,
        options: NoteAttachmentKind.values.where(kinds.contains).toList(),
        optionLabelBuilder: (kind) =>
            NoteAttachmentKindUiModel.from(kind, localizer).label,
      ),
    );
    if (kind == null || !context.mounted) {
      return;
    }

    context.read<NoteAttachmentsBloc>().add(
      NoteAttachmentsEvent.pickRequested(kind),
    );
  }

  void onStateChanged(BuildContext context, NoteAttachmentsState state) {
    if (state.pickException case final exception?) {
      NotificationSnackBar.showExceptionMessage(context, exception: exception);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return BlocConsumer<NoteAttachmentsBloc, NoteAttachmentsState>(
      listenWhen: (previous, current) =>
          previous.pickException != current.pickException,
      listener: onStateChanged,
      builder: (context, state) {
        final bloc = context.read<NoteAttachmentsBloc>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(localizer.noteAttachments),
            GroupedRowsCard(
              children: [
                for (final upload in state.uploads) ...[
                  NoteAttachmentTile(
                    upload: upload,
                    onRetry: () =>
                        bloc.add(NoteAttachmentsEvent.retried(upload.id)),
                    onRemove: () =>
                        bloc.add(NoteAttachmentsEvent.removed(upload.id)),
                  ),
                ],
                AppListTile(
                  icon: UiSvgIcons.plusSign,
                  title: localizer.noteAttachmentAdd,
                  subtitle: state.canAddMore
                      ? null
                      : localizer.noteIssueTooManyAttachments(
                          NoteRules.maxAttachments,
                        ),
                  onTap: state.canPick
                      ? () => pickKind(context, state.kinds)
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
