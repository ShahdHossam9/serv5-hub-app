import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/task_entity.dart';
import '../entities/task_page_entity.dart';

abstract interface class TasksRepository {
  Future<Either<Failure, TaskPageEntity>> getTasks({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
    String? teamId,
  });

  Future<Either<Failure, TaskEntity>> getTask(String id);

  Future<Either<Failure, void>> createTask({
    required String title,
    required DateTime dueAt,
    required TaskPriority priority,
    String? description,
    String? team,
    String? teamId,
    required List<int> assigneeIds,
  });

  Future<Either<Failure, void>> updateTaskStatus(String id, TaskStatus status);

  Future<Either<Failure, void>> reassignAbsentTasks(
    String employeeId, {
    String? reason,
  });
}
