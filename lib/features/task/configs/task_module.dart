import 'package:starter/core/di/app_module.dart';
import 'package:starter/core/di/mock_or_prod.dart';
import 'package:starter/core/global/global_variables.dart';
import 'package:starter/features/task/data/api_task_data_source.dart';
import 'package:starter/features/task/data/mock/mock_task_data_source.dart';
import 'package:starter/features/task/domain/task_data_source.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/ui/calendar/bloc/calendar_bloc.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/create/bloc/task_creation_bloc.dart';
import 'package:starter/features/task/ui/list/bloc/tasks_list_bloc.dart';
import 'package:starter/features/task/ui/search/bloc/tasks_search_bloc.dart';
import 'package:starter_toolkit/data/client/api_client.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class TaskModule extends AppModule {
  @override
  bool get requiresReconfiguration => true;

  @override
  List<Unregister> get unregisterCallbacks => [
    sl.unregisterIfRegistered<TaskDeleteBloc>,
    sl.unregisterIfRegistered<TaskCreationBloc>,
    sl.unregisterIfRegistered<TasksSearchBloc>,
    sl.unregisterIfRegistered<TasksListBloc>,
    sl.unregisterIfRegistered<CalendarBloc>,
    sl.unregisterIfRegistered<TaskRepository>,
    sl.unregisterIfRegistered<TaskDataSource>,
  ];

  @override
  void register() {
    sl
      ..registerSingleton<TaskDataSource>(
        mockOrProd(
          mock: () => MockTaskDataSource(sl<MockNetworkBehavior>()),
          prod: () => ApiTaskDataSource(sl<ApiClient>()),
        ),
        lazy: true,
      )
      ..registerSingleton(
        () => TaskRepository(
          const RawRepositoryExecutor().withErrorHandling(),
          sl<TaskDataSource>(),
        ),
        lazy: true,
        dispose: (repository) => repository.dispose(),
      )
      ..registerFactory(() => CalendarBloc(sl<TaskRepository>()))
      ..registerFactory(() => TasksListBloc(sl<TaskRepository>()))
      ..registerFactory(() => TasksSearchBloc(sl<TaskRepository>()))
      ..registerFactory(() => TaskCreationBloc(sl<TaskRepository>()))
      ..registerFactory(() => TaskDeleteBloc(sl<TaskRepository>()));
  }
}
