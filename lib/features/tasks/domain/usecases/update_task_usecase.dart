import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Either<Failure, void>> call(String id, TaskStatus status) =>
      _repository.updateTaskStatus(id, status);
}
