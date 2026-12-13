import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/common/widget/task_list_item_tile.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/utils/date/date_time_extension.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

class TaskDateGroupCard extends StatelessWidget {
  const TaskDateGroupCard({required this.date, required this.tasks, super.key});

  final DateTime date;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;
    final textStyles = ThemeProvider.of(context).textStyles;

    final localizer = Localizer.of(context);
    final dateLabel = _getDateLabel(context, date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              children: [
                SectionLabel(dateLabel, padding: EdgeInsets.zero),
                Text(
                  localizer.tasksCount(tasks.length),
                  style: textStyles.regularBody13.copyWith(
                    color: theme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GroupedRowsCard(
            children: [
              for (final task in tasks) ...[TaskListItemTile(task: task)],
            ],
          ),
        ],
      ),
    );
  }

  String _getDateLabel(BuildContext context, DateTime date) {
    if (date.isToday) {
      return Localizer.of(context).today;
    }

    if (date.isTomorrow) {
      return Localizer.of(context).tomorrow;
    }

    return DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).languageCode,
    ).format(date);
  }
}
