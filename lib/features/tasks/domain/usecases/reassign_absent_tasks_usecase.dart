import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../repo/tasks_repository.dart';

class ReassignAbsentTasksUseCase {
  const ReassignAbsentTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<Either<Failure, void>> call(String employeeId, {String? reason}) =>
      _repository.reassignAbsentTasks(employeeId, reason: reason);
}
