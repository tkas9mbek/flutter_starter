part of 'task_delete_bloc.dart';

@freezed
sealed class TaskDeleteEvent with _$TaskDeleteEvent {
  const factory TaskDeleteEvent.deleted(String taskId) =
      _DeletedTaskDeleteEvent;
}

@freezed
sealed class TaskDeleteState with _$TaskDeleteState {
  const factory TaskDeleteState.initial() = InitialTaskDeleteState;

  const factory TaskDeleteState.loading(String taskId) = LoadingTaskDeleteState;

  const factory TaskDeleteState.success(String taskId) = SuccessTaskDeleteState;

  const factory TaskDeleteState.failure(String taskId, AppException exception) =
      FailureTaskDeleteState;

  const TaskDeleteState._();

  bool get isLoading => this is LoadingTaskDeleteState;

  bool isFinishedFor(String taskId) => switch (this) {
    SuccessTaskDeleteState(taskId: final id) ||
    FailureTaskDeleteState(taskId: final id) => id == taskId,
    InitialTaskDeleteState() || LoadingTaskDeleteState() => false,
  };
}
