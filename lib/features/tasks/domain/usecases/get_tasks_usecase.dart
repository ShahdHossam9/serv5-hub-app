import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class GetTasksUseCase {
  const GetTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<List<TaskEntity>> call() => _repository.getTasks();
}
