import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/common/widget/delete_task_dialog.dart';
import 'package:starter/features/task/ui/common/widget/task_list_item_tile.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';

import '../../../support/pump.dart';
import '../model/task_mock_models.dart';

class _MockTaskDeleteBloc extends MockBloc<TaskDeleteEvent, TaskDeleteState>
    implements TaskDeleteBloc {}

void main() {
  final task = TaskMockModels.task1;
  final deleted = TaskDeleteEvent.deleted(task.id);
  late _MockTaskDeleteBloc bloc;
  late StreamController<TaskDeleteState> states;

  setUp(() {
    bloc = _MockTaskDeleteBloc();
    states = StreamController<TaskDeleteState>.broadcast();
    whenListen(
      bloc,
      states.stream,
      initialState: const TaskDeleteState.initial(),
    );
  });

  tearDown(() => states.close());

  void answerDeleteWith(List<TaskDeleteState> results) => when(
    () => bloc.add(deleted),
  ).thenAnswer((_) => results.forEach(states.add));

  Future<void> pumpTile(WidgetTester tester) async {
    await tester.pumpWidget(
      wrapWidget(
        BlocProvider<TaskDeleteBloc>.value(
          value: bloc,
          child: ListView(children: [TaskListItemTile(task: task)]),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> swipeAndAnswer(
    WidgetTester tester, {
    required bool confirm,
  }) async {
    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();

    final localizer = Localizer.of(
      tester.element(find.byType(DeleteTaskDialog)),
    );
    await tester.tap(find.text(confirm ? localizer.delete : localizer.cancel));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the row when the delete fails', (tester) async {
    answerDeleteWith([
      TaskDeleteState.loading(task.id),
      TaskDeleteState.failure(task.id, const NoInternetException()),
    ]);
    await pumpTile(tester);

    await swipeAndAnswer(tester, confirm: true);

    expect(find.text(task.title), findsOneWidget);
    expect(tester.takeException(), isNull);
    verify(() => bloc.add(deleted)).called(1);
  });

  testWidgets('ignores the result of another task', (tester) async {
    answerDeleteWith([
      TaskDeleteState.loading(task.id),
      const TaskDeleteState.success('another-task'),
      TaskDeleteState.failure(task.id, const NoInternetException()),
    ]);
    await pumpTile(tester);

    await swipeAndAnswer(tester, confirm: true);

    expect(find.text(task.title), findsOneWidget);
  });

  testWidgets('removes the row once the delete succeeds', (tester) async {
    answerDeleteWith([
      TaskDeleteState.loading(task.id),
      TaskDeleteState.success(task.id),
    ]);
    await pumpTile(tester);

    await swipeAndAnswer(tester, confirm: true);

    expect(find.text(task.title), findsNothing);
    verify(() => bloc.add(deleted)).called(1);
  });

  testWidgets('keeps the row and sends nothing when cancelled', (tester) async {
    await pumpTile(tester);

    await swipeAndAnswer(tester, confirm: false);

    expect(find.text(task.title), findsOneWidget);
    verifyNever(() => bloc.add(deleted));
  });
}
