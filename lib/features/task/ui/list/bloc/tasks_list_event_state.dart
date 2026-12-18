part of 'tasks_list_bloc.dart';

@freezed
sealed class TasksListEvent with _$TasksListEvent {
  const factory TasksListEvent.requested() = _RequestedTasksListEvent;

  const factory TasksListEvent.refreshed() = _RefreshedTasksListEvent;
}

@freezed
sealed class TasksListState with _$TasksListState {
  const TasksListState._();

  const factory TasksListState.initial() = InitialTasksListState;
  const factory TasksListState.loading() = LoadingTasksListState;
  const factory TasksListState.success({
    required List<Task> tasks,
    required Map<DateTime, List<Task>> groupedTasks,
  }) = SuccessTasksListState;
  const factory TasksListState.failure(AppException exception) =
      FailureTasksListState;

  bool get isLoading => this is LoadingTasksListState;
}
