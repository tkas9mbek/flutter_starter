import '../../domain/task_data_source.dart';

// Good: a mock/ twin may keep an abstract base.
abstract class BaseTaskDataSource implements TaskDataSource {}

class MockTaskDataSource extends BaseTaskDataSource {
  @override
  Future<int> count() async => 3;
}
