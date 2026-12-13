// Good: the abstract data source lives in domain/; a Fake* class is a twin.
abstract class TaskDataSource {
  Future<int> count();
}

class FakeTaskDataSource implements TaskDataSource {
  @override
  Future<int> count() async => 0;
}

// expect_lint: repository_data_source_roles
class LocalTaskDataSource implements TaskDataSource {
  @override
  Future<int> count() async => 1;
}
