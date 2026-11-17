import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<void> call(TaskEntity task) => _repository.createTask(task);
}
