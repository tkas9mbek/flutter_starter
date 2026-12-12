// Good: domain and model imports; a file named data.dart outside data/.
import '../../domain/task_repository.dart';
import '../../model/data.dart';

class TaskView {
  const TaskView(this.repository, this.data);

  final TaskRepository repository;
  final Data data;
}
