import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class GetTaskUseCase {
  const GetTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Either<Failure, TaskEntity>> call(String id) =>
      _repository.getTask(id);
}
