import 'task_data_source.dart';

// Good: a concrete repository over an abstract data source.
class TaskRepository {
  const TaskRepository(this._dataSource);

  final TaskDataSource _dataSource;

  Future<int> count() => _dataSource.count();
}

// expect_lint: repository_data_source_roles
abstract class UserRepository {}

// expect_lint: repository_data_source_roles
sealed class ProfileRepository {}
