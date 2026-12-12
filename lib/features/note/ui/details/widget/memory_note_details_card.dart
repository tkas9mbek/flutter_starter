import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';

// Attachments are listed by name only; viewing them is out of scope.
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
          AppListTile(icon: UiSvgIcons.documentGlyph, title: attachment.name),
        ],
      ],
    );
  }
}
