import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/task_entity.dart';
import '../repo/tasks_repository.dart';

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Either<Failure, void>> call({
    required String title,
    required DateTime dueAt,
    required TaskPriority priority,
    String? description,
    String? team,
    String? teamId,
    required List<int> assigneeIds,
  }) {
    return _repository.createTask(
      title: title,
      dueAt: dueAt,
      priority: priority,
      description: description,
      team: team,
      teamId: teamId,
      assigneeIds: assigneeIds,
    );
  }
}
