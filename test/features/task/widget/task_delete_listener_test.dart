import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/task/ui/common/bloc/task_delete_bloc.dart';
import 'package:starter/features/task/ui/common/widget/task_delete_listener.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_uikit/l10n/generated/l10n.dart';
import 'package:starter_uikit/theme/theme_provider.dart';

import '../../../support/pump.dart';

class _MockTaskDeleteBloc extends MockBloc<TaskDeleteEvent, TaskDeleteState>
    implements TaskDeleteBloc {}

void main() {
  const taskId = 'task-1';

  Future<int> pumpWithState(WidgetTester tester, TaskDeleteState state) async {
    final bloc = _MockTaskDeleteBloc();
    whenListen(
      bloc,
      Stream.value(state),
      initialState: const TaskDeleteState.initial(),
    );
    var deletedCalls = 0;

    // The snackbar is an overlay entry, so the theme must sit above the app.
    await tester.pumpWidget(
      ThemeProvider(
        child: wrapWidget(
          BlocProvider<TaskDeleteBloc>.value(
            value: bloc,
            child: TaskDeleteListener(
              onDeleted: () => deletedCalls++,
              child: const SizedBox(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    return deletedCalls;
  }

  testWidgets('shows the exception message when a delete fails', (
    tester,
  ) async {
    final deletedCalls = await pumpWithState(
      tester,
      const TaskDeleteState.failure(taskId, NoInternetException()),
    );

    final context = tester.element(find.byType(TaskDeleteListener));
    expect(
      find.text(UikitLocalizer.of(context).errorMessageNoConnection),
      findsOneWidget,
    );
    expect(deletedCalls, 0);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('shows the success message and reports the delete', (
    tester,
  ) async {
    final deletedCalls = await pumpWithState(
      tester,
      const TaskDeleteState.success(taskId),
    );

    final context = tester.element(find.byType(TaskDeleteListener));
    expect(
      find.text(Localizer.of(context).taskDeletedSuccessfully),
      findsOneWidget,
    );
    expect(deletedCalls, 1);

    await tester.pump(const Duration(seconds: 3));
  });
}
