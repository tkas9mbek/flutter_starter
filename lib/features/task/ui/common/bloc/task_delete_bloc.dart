import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

part 'task_delete_bloc.freezed.dart';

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

class TaskDeleteBloc extends Bloc<TaskDeleteEvent, TaskDeleteState> {
  TaskDeleteBloc(this._taskRepository)
    : super(const TaskDeleteState.initial()) {
    on<_DeletedTaskDeleteEvent>(_onDeleted, transformer: _droppablePerTask());
  }

  final TaskRepository _taskRepository;

  // One bloc serves a whole list: a repeat delete of a task is dropped, a delete of another task still runs.
  static EventTransformer<_DeletedTaskDeleteEvent> _droppablePerTask() =>
      (events, mapper) => events
          .groupBy((event) => event.taskId)
          .flatMap(
            (taskEvents) =>
                droppable<_DeletedTaskDeleteEvent>()(taskEvents, mapper),
          );

  Future<void> _onDeleted(
    _DeletedTaskDeleteEvent event,
    Emitter<TaskDeleteState> emit,
  ) async {
    emit(TaskDeleteState.loading(event.taskId));

    try {
      await _taskRepository.deleteTask(event.taskId);

      return emit(TaskDeleteState.success(event.taskId));
    } on AppException catch (e) {
      return emit(TaskDeleteState.failure(event.taskId, e));
    }
  }
}
