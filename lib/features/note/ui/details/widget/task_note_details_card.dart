import 'package:flutter/material.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_functions.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/misc/status_pill.dart';

class TaskNoteDetailsCard extends StatelessWidget {
  const TaskNoteDetailsCard({required this.note, super.key});

  final TaskNote note;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;
    final pill = switch ((note.isDone, note.isOverdue(DateTime.now()))) {
      (true, _) => StatusPill(label: localizer.noteDone, color: theme.success),
      (false, true) => StatusPill(
        label: localizer.noteOverdue,
        color: theme.error,
      ),
      (false, false) => StatusPill(
        label: localizer.noteOpen,
        color: theme.info,
      ),
    };

    return GroupedRowsCard(
      children: [
        if (note.dueDate case final dueDate?) ...[
          AppListTile(
            icon: UiSvgIcons.calendarDates,
            title: localizer.noteDueDate,
            value: getLocalizedDateLabel(context, dueDate),
          ),
        ],
        AppListTile(
          icon: UiSvgIcons.checkMark,
          title: localizer.status,
          trailing: pill,
        ),
      ],
    );
  }
}
