// ignore_for_file: avoid_getit_outside_ui — proves a reason after the rule name keeps the file-level ignore working

import '../di/locator.dart';

class IgnoredTask {
  int get count => getIt<int>();
}
