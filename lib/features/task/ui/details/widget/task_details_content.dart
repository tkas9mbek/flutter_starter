import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/common/widget/task_status_pill.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/misc/bordered_card.dart';
import 'package:starter_uikit/widgets/misc/grouped_row.dart';
import 'package:starter_uikit/widgets/misc/grouped_rows_card.dart';
import 'package:starter_uikit/widgets/text/section_label.dart';

class TaskDetailsContent extends StatelessWidget {
  const TaskDetailsContent({required this.task, super.key});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final textStyles = ThemeProvider.of(context).textStyles;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(task.title, style: textStyles.mediumTitle20),
        const SizedBox(height: 24),
        GroupedRowsCard(
          children: [
            GroupedRow(
              icon: UiSvgIcons.calendarDates,
              title: localizer.calendar,
              value: DateFormat('dd MMMM yyyy').format(task.date),
            ),
            GroupedRow(
              icon: UiSvgIcons.clockTime,
              title: localizer.startTime,
              value: DateFormat.Hm().format(task.startTime),
            ),
            GroupedRow(
              icon: UiSvgIcons.clockTime,
              title: localizer.endTime,
              value: DateFormat.Hm().format(task.endTime),
            ),
            GroupedRow(
              icon: UiSvgIcons.checkMark,
              title: localizer.status,
              trailing: TaskStatusPill(isCompleted: task.isCompleted),
            ),
          ],
        ),
        if (task.description.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionLabel(localizer.description),
          BorderedCard(
            padding: const EdgeInsets.all(16),
            child: Text(task.description, style: textStyles.regularBody14),
          ),
        ],
      ],
    );
  }
}
