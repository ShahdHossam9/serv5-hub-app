import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/task_page_entity.dart';
import '../repo/tasks_repository.dart';

class GetTasksUseCase {
  const GetTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<Either<Failure, TaskPageEntity>> call({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
    String? teamId,
  }) {
    return _repository.getTasks(
      status: status,
      priority: priority,
      search: search,
      page: page,
      perPage: perPage,
      teamId: teamId,
    );
  }
}
