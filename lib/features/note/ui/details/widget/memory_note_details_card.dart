import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_attachment.dart';
import 'package:starter/features/note/ui/common/model/note_attachment_kind_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

// One row per attachment with its kind and size; opening the file is out of scope.
class MemoryNoteDetailsCard extends StatelessWidget {
  const MemoryNoteDetailsCard({required this.note, super.key});

  final MemoryNote note;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return GroupedRowsCard(
      children: [
        AppListTile(
          icon: UiSvgIcons.calendarDates,
          title: localizer.noteHappenedOn,
          value: getLocalizedDateLabel(context, note.happenedOn),
        ),
        if (note.attachments.isEmpty) ...[
          AppListTile(
            icon: UiSvgIcons.documentGlyph,
            title: localizer.noteNoAttachments,
          ),
        ],
        for (final attachment in note.attachments) ...[
          _AttachmentRow(attachment: attachment),
        ],
      ],
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({required this.attachment});

  final NoteAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final kindUi = NoteAttachmentKindUiModel.from(attachment.kind, localizer);

    return AppListTile(
      icon: kindUi.icon,
      title: attachment.name,
      subtitle: kindUi.formatSummary(attachment.sizeBytes, localizer),
    );
  }
}
