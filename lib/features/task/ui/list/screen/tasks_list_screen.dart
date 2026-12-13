import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/core/router/app_router.dart';
import 'package:starter/core/teaching/model/teaching_screen.dart';
import 'package:starter/core/teaching/ui/sheet/widget/teaching_button.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/common/widget/task_delete_listener.dart';
import 'package:starter/features/task/ui/list/bloc/tasks_list_bloc.dart';
import 'package:starter/features/task/ui/list/widget/tasks_list_status_body.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_uikit/resources/resources.dart';
import 'package:starter_uikit/theme/theme_provider.dart';
import 'package:starter_uikit/widgets/app_bar/title_app_bar.dart';
import 'package:starter_uikit/widgets/button/app_add_button.dart';
import 'package:starter_uikit/widgets/media/svg_icon.dart';
import 'package:starter_uikit/widgets/screen/multi_bloc_refresh_indicator.dart';

@RoutePage()
class TasksListScreen extends StatelessWidget {
  const TasksListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              getIt<TasksListBloc>()..add(const TasksListEvent.requested()),
        ),
        BlocProvider(create: (context) => getIt<TaskDeleteBloc>()),
      ],
      child: const _TasksListView(),
    );
  }
}

class _TasksListView extends StatelessWidget {
  const _TasksListView();

  @override
  Widget build(BuildContext context) {
    final localizer = Localizer.of(context);
    final theme = ThemeProvider.of(context).theme;

    return TaskDeleteListener(
      child: Scaffold(
        appBar: TitleAppBar(
          title: localizer.tasks,
          actions: [
            IconButton(
              tooltip: localizer.search,
              icon: SvgIcon(UiSvgIcons.searchGlyph, color: theme.textPrimary),
              onPressed: () => context.router.push(const TasksSearchRoute()),
            ),
            const TeachingButton(screen: TeachingScreen.tasksList),
          ],
        ),
        floatingActionButton: AppAddButton(
          tooltip: localizer.createTask,
          onPressed: () => context.router.push(const TaskCreateRoute()),
        ),
        body: MultiBlocRefreshIndicator(
          blocs: [context.read<TasksListBloc>()],
          onRefresh: () async => context.read<TasksListBloc>().add(
            const TasksListEvent.refreshed(),
          ),
          child: BlocBuilder<TasksListBloc, TasksListState>(
            builder: (context, state) => TasksListStatusBody(state: state),
          ),
        ),
      ),
    );
  }
}
