import '../../di/locator.dart';

/// Good: a screen resolves its dependencies through [getIt].
class TaskScreen {
  int read() => getIt<int>();
}
