import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<void> call(TaskEntity task) => _repository.updateTask(task);
}
