import '../../domain/entities/task_entity.dart';
import '../../domain/repo/tasks_repository.dart';
import '../datasource/tasks_local_data_source.dart';
import '../models/task_model.dart';

class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl(this._dataSource);

  final TasksLocalDataSource _dataSource;

  @override
  Future<List<TaskEntity>> getTasks() async {
    final List<TaskModel> tasks = await _dataSource.getTasks();
    return tasks.map((TaskModel task) => task.toEntity()).toList();
  }

  @override
  Future<void> createTask(TaskEntity task) =>
      _dataSource.createTask(TaskModel.fromEntity(task));

  @override
  Future<void> updateTask(TaskEntity task) =>
      _dataSource.updateTask(TaskModel.fromEntity(task));
}
