// expect_lint: ui_skips_data_layer
import 'package:starter_lints_fixtures/ui_skips_data_layer/data/mock/mock_task_api.dart';
// expect_lint: ui_skips_data_layer
import '../../data/task_api.dart';
import '../../domain/task_repository.dart';

// expect_lint: ui_skips_data_layer
export '../../data/task_api.dart';

class TaskScreen {
  const TaskScreen(this.repository, this.api, this.mock);

  final TaskRepository repository;
  final TaskApi api;
  final MockTaskApi mock;
}
