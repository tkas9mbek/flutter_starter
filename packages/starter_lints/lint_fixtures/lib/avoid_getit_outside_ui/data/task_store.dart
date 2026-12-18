import 'package:get_it/get_it.dart';

import '../di/locator.dart' show getIt, sl;

class TaskStore {
  // expect_lint: avoid_getit_outside_ui
  int get count => getIt<int>();

  // expect_lint: avoid_getit_outside_ui
  int get slCount => sl<int>();

  // expect_lint: avoid_getit_outside_ui
  bool get ready => GetIt.I.isRegistered<int>();

  // expect_lint: avoid_getit_outside_ui
  String get name => GetIt.instance<String>();
}
