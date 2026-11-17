import '../entities/task_entity.dart';

abstract interface class TasksRepository {
  Future<List<TaskEntity>> getTasks();

  Future<void> createTask(TaskEntity task);

  Future<void> updateTask(TaskEntity task);
}
