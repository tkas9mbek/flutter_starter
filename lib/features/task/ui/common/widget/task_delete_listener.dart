import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

class TaskDeleteListener extends StatelessWidget {
  const TaskDeleteListener({required this.child, this.onDeleted, super.key});

  final Widget child;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskDeleteBloc, TaskDeleteState>(
      listener: (context, state) {
        if (state is SuccessTaskDeleteState) {
          NotificationSnackBar.show(
            context,
            NotificationSnackBar.success(
              text: Localizer.of(context).taskDeletedSuccessfully,
            ),
          );
          onDeleted?.call();
        }

        if (state case FailureTaskDeleteState(:final exception)) {
          NotificationSnackBar.showExceptionMessage(
            context,
            exception: exception,
          );
        }
      },
      child: child,
    );
  }
}
