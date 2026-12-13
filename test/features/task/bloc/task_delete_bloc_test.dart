import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/task/domain/task_data_source.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockTaskDataSource extends Mock implements TaskDataSource {}

void main() {
  late TaskDeleteBloc taskDeleteBloc;
  late MockTaskRepository mockTaskRepository;

  setUp(() {
    mockTaskRepository = MockTaskRepository();
    taskDeleteBloc = TaskDeleteBloc(mockTaskRepository);
  });

  test(
    'initial state is initial()',
    () => expect(taskDeleteBloc.state, const TaskDeleteState.initial()),
  );

  group('on deleted() event', () {
    const taskId = 'task-123';
    const event = TaskDeleteEvent.deleted(taskId);
    const exception = ServerException(statusCode: 500);

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'emits [loading, success] when delete is successful',
      build: () {
        when(
          () => mockTaskRepository.deleteTask(taskId),
        ).thenAnswer((_) async {});

        return taskDeleteBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.success(taskId),
      ],
      verify: (_) =>
          verify(() => mockTaskRepository.deleteTask(taskId)).called(1),
    );

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'emits [loading, failure] when delete fails',
      build: () {
        when(() => mockTaskRepository.deleteTask(taskId)).thenThrow(exception);

        return taskDeleteBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.failure(taskId, exception),
      ],
      verify: (_) =>
          verify(() => mockTaskRepository.deleteTask(taskId)).called(1),
    );

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'emits [loading, failure] with NoInternetException',
      build: () {
        when(
          () => mockTaskRepository.deleteTask(taskId),
        ).thenThrow(const NoInternetException());

        return taskDeleteBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.failure(taskId, NoInternetException()),
      ],
    );

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'emits [loading, failure] with ForbiddenException',
      build: () {
        when(
          () => mockTaskRepository.deleteTask(taskId),
        ).thenThrow(const ForbiddenException());

        return taskDeleteBloc;
      },
      act: (bloc) => bloc.add(event),
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.failure(taskId, ForbiddenException()),
      ],
    );

    late MockTaskDataSource dataSource;
    late Completer<void> heldDelete;

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'drops a second delete while the first is pending',
      build: () {
        dataSource = MockTaskDataSource();
        heldDelete = Completer<void>();
        when(
          () => dataSource.deleteTask(taskId),
        ).thenAnswer((_) => heldDelete.future);

        return TaskDeleteBloc(
          TaskRepository(
            const RawRepositoryExecutor().withErrorHandling(),
            dataSource,
          ),
        );
      },
      act: (bloc) => dispatchTwiceWhileHeld(bloc, event, heldDelete.complete),
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.success(taskId),
      ],
      verify: (_) => verify(() => dataSource.deleteTask(taskId)).called(1),
    );

    late Completer<void> heldOtherDelete;

    blocTest<TaskDeleteBloc, TaskDeleteState>(
      'runs a delete of another task while the first is pending',
      build: () {
        heldDelete = Completer<void>();
        heldOtherDelete = Completer<void>();
        when(
          () => mockTaskRepository.deleteTask(taskId),
        ).thenAnswer((_) => heldDelete.future);
        when(
          () => mockTaskRepository.deleteTask('task-456'),
        ).thenAnswer((_) => heldOtherDelete.future);

        return taskDeleteBloc;
      },
      act: (bloc) async {
        bloc
          ..add(event)
          ..add(const TaskDeleteEvent.deleted('task-456'));
        await pumpEventQueue();
        heldOtherDelete.complete();
        await pumpEventQueue();
        heldDelete.complete();
      },
      expect: () => [
        const TaskDeleteState.loading(taskId),
        const TaskDeleteState.loading('task-456'),
        const TaskDeleteState.success('task-456'),
        const TaskDeleteState.success(taskId),
      ],
    );
  });

  group('state helper methods', () {
    const taskId = 'task-123';
    const initialState = TaskDeleteState.initial();
    const successState = TaskDeleteState.success(taskId);
    const loadingState = TaskDeleteState.loading(taskId);
    const failureState = TaskDeleteState.failure(
      taskId,
      ServerException(statusCode: 500),
    );

    test('isLoading returns true for loading state', () {
      taskDeleteBloc.emit(loadingState);
      expect(taskDeleteBloc.state.isLoading, isTrue);
    });

    test('isLoading returns false for non-loading states', () {
      taskDeleteBloc.emit(initialState);
      expect(taskDeleteBloc.state.isLoading, isFalse);

      taskDeleteBloc.emit(successState);
      expect(taskDeleteBloc.state.isLoading, isFalse);

      taskDeleteBloc.emit(failureState);
      expect(taskDeleteBloc.state.isLoading, isFalse);
    });

    final finishedCases = <TaskDeleteState, bool>{
      initialState: false,
      loadingState: false,
      successState: true,
      failureState: true,
      const TaskDeleteState.success('other-task'): false,
    };

    for (final MapEntry(key: state, value: expected) in finishedCases.entries) {
      test(
        'isFinishedFor($taskId) is $expected for $state',
        () => expect(state.isFinishedFor(taskId), expected),
      );
    }
  });
}
