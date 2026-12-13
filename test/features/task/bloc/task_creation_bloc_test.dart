import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/task/domain/task_data_source.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter/features/task/model/task_create_request.dart';
import 'package:starter/features/task/ui/create/bloc/task_creation_bloc.dart';
import 'package:starter/features/task/ui/create/model/task_create_form.dart';
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

import '../model/task_mock_models.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockTaskDataSource extends Mock implements TaskDataSource {}

void main() {
  late MockTaskRepository repository;

  final form = TaskCreateForm(
    title: 'New Task',
    description: 'New Description',
    date: DateTime(2025, 1, 20),
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 10, minute: 30),
  );
  final expectedRequest = TaskCreateRequest(
    title: 'New Task',
    description: 'New Description',
    date: DateTime(2025, 1, 20),
    startTime: DateTime(2025, 1, 20, 9, 0),
    endTime: DateTime(2025, 1, 20, 10, 30),
  );

  setUpAll(() => registerFallbackValue(expectedRequest));

  setUp(() => repository = MockTaskRepository());

  test(
    'initial state is initial()',
    () => expect(
      TaskCreationBloc(repository).state,
      const TaskCreationState.initial(),
    ),
  );

  group('on submitted() event', () {
    blocTest<TaskCreationBloc, TaskCreationState>(
      'emits [loading, success] and sends the form merged into a request',
      build: () {
        when(
          () => repository.createTask(any()),
        ).thenAnswer((_) async => TaskMockModels.task3);

        return TaskCreationBloc(repository);
      },
      act: (bloc) => bloc.add(TaskCreationEvent.submitted(form)),
      expect: () => [
        const TaskCreationState.loading(),
        TaskCreationState.success(TaskMockModels.task3),
      ],
      verify: (_) => expect(
        verify(() => repository.createTask(captureAny())).captured.single,
        expectedRequest,
      ),
    );

    blocTest<TaskCreationBloc, TaskCreationState>(
      'emits [loading, failure] when creation throws',
      build: () {
        when(
          () => repository.createTask(any()),
        ).thenThrow(const ServerException(statusCode: 500));

        return TaskCreationBloc(repository);
      },
      act: (bloc) => bloc.add(TaskCreationEvent.submitted(form)),
      expect: () => [
        const TaskCreationState.loading(),
        isA<FailureTaskCreationState>().having(
          (state) => state.exception,
          'exception',
          isA<ServerException>(),
        ),
      ],
    );

    late MockTaskDataSource dataSource;
    late Completer<Task> heldCreate;

    blocTest<TaskCreationBloc, TaskCreationState>(
      'drops a second submit while the first is pending',
      build: () {
        dataSource = MockTaskDataSource();
        heldCreate = Completer<Task>();
        when(
          () => dataSource.createTask(any()),
        ).thenAnswer((_) => heldCreate.future);

        return TaskCreationBloc(
          TaskRepository(
            const RawRepositoryExecutor().withErrorHandling(),
            dataSource,
          ),
        );
      },
      act: (bloc) => dispatchTwiceWhileHeld(
        bloc,
        TaskCreationEvent.submitted(form),
        () => heldCreate.complete(TaskMockModels.task3),
      ),
      expect: () => [
        const TaskCreationState.loading(),
        TaskCreationState.success(TaskMockModels.task3),
      ],
      verify: (_) =>
          verify(() => dataSource.createTask(expectedRequest)).called(1),
    );
  });
}
