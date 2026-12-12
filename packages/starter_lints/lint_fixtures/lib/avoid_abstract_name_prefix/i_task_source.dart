// expect_lint: avoid_abstract_name_prefix
abstract class ITaskSource {
  void load();
}

// expect_lint: avoid_abstract_name_prefix
sealed class AbstractTaskEvent {}

// expect_lint: avoid_abstract_name_prefix
mixin ILoggable {}
