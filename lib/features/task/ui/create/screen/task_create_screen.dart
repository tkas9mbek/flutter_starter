import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/task/ui/create/bloc/task_creation_bloc.dart';
import 'package:starter/features/task/ui/create/model/task_create_form.dart';
import 'package:starter/features/task/ui/create/widget/task_create_form_fields.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/button/app_elevated_button.dart';
import 'package:starter_uikit/widgets/form/app_form.dart';
import 'package:starter_uikit/widgets/misc/unfocus_area.dart';
import 'package:starter_uikit/widgets/size/safe_vertical_box.dart';
import 'package:starter_uikit/widgets/status/notification_snack_bar.dart';

@RoutePage()
class TaskCreateScreen extends StatelessWidget {
  const TaskCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskCreationBloc>(
      create: (context) => getIt<TaskCreationBloc>(),
      child: const _TaskCreateView(),
    );
  }
}

class _TaskCreateView extends StatefulWidget {
  const _TaskCreateView();

  @override
  State<_TaskCreateView> createState() => _TaskCreateViewState();
}

class _TaskCreateViewState extends State<_TaskCreateView> {
  final formKey = GlobalKey<AppFormState>();

  void onSubmitted(BuildContext context) {
    if (!formKey.currentState!.saveAndValidate()) {
      return;
    }

    final form = TaskCreateForm.fromForm(formKey.currentState!.value);
    context.read<TaskCreationBloc>().add(TaskCreationEvent.submitted(form));
  }

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);

    return BlocConsumer<TaskCreationBloc, TaskCreationState>(
      listener: (context, state) {
        if (state is SuccessTaskCreationState) {
          NotificationSnackBar.show(
            context,
            NotificationSnackBar.success(
              text: localizer.taskCreatedSuccessfully,
            ),
          );
          unawaited(context.router.maybePop());
        }

        if (state case FailureTaskCreationState(:final exception)) {
          NotificationSnackBar.showExceptionMessage(
            context,
            exception: exception,
          );
        }
      },
      builder: (context, state) => AppForm(
        key: formKey,
        child: UnfocusArea(
          child: Scaffold(
            appBar: TitleAppBar(
              title: localizer.createTask,
              actions: const [
                TeachingButton(screen: TeachingScreen.taskCreate),
              ],
            ),
            body: Column(
              children: [
                const Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: TaskCreateFormFields(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppElevatedButton.big(
                    context: context,
                    text: localizer.create,
                    loading: state.isLoading,
                    onPressed: () => onSubmitted(context),
                  ),
                ),
                const SafeVerticalBox(bottom: true, height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
