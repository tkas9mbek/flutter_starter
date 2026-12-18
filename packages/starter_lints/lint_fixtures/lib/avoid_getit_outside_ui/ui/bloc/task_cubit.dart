import 'package:bloc/bloc.dart';

import '../../di/locator.dart';

class TaskCubit extends Cubit<int> {
  TaskCubit() : super(0);

  // expect_lint: avoid_getit_outside_ui
  void reload() => emit(getIt<int>());

  // expect_lint: avoid_getit_outside_ui
  void reloadViaSl() => emit(sl<int>());
}
