import '../domain/task_data_source.dart';

// Good: the implementation lives in data/.
class ApiTaskDataSource implements TaskDataSource {
  @override
  Future<int> count() async => 2;
}

// expect_lint: repository_data_source_roles
abstract class RemoteTaskDataSource implements TaskDataSource {}

// expect_lint: repository_data_source_roles
abstract interface class CachedTaskDataSource {}
