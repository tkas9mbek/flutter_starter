import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/common/widget/delete_task_dialog.dart';
import 'package:starter/features/task/ui/common/widget/task_status_pill.dart';
import 'package:starter_toolkit/utils/functions/format_time_range.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/misc/app_list_tile.dart';

class TaskListItemTile extends StatelessWidget {
  const TaskListItemTile({required this.task, super.key});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context).theme;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: theme.error,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SvgIcon(UiSvgIcons.trashDelete, color: theme.onStatus),
          ),
        ),
      ),
      confirmDismiss: (_) => _confirmAndDelete(context),
      child: AppListTile(
        title: task.title,
        subtitle: formatTimeRange(task.startTime, task.endTime),
        trailing: TaskStatusPill(isCompleted: task.isCompleted),
        onTap: () => context.router.push(TaskDetailsRoute(task: task)),
      ),
    );
  }

  // The row may only collapse once the task is gone: a collapsed Dismissible cannot be brought back.
  Future<bool> _confirmAndDelete(BuildContext context) async {
    final confirmed = await DeleteTaskDialog.confirm(context);
    if (!confirmed || !context.mounted) {
      return false;
    }

    final bloc = context.read<TaskDeleteBloc>();
    final result = bloc.stream.firstWhere(
      (state) => state.isFinishedFor(task.id),
      orElse: TaskDeleteState.initial,
    );
    bloc.add(TaskDeleteEvent.deleted(task.id));

    return await result is SuccessTaskDeleteState;
  }
}
