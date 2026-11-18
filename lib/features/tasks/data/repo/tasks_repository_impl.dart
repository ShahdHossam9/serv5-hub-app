import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_page_entity.dart';
import '../../domain/repo/tasks_repository.dart';
import '../datasource/tasks_remote_data_source.dart';
import '../models/task_create_request_model.dart';

class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl(this._dataSource);

  final TasksRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, TaskPageEntity>> getTasks({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
  }) async {
    try {
      final TaskPageEntity taskPage = await _dataSource.getTasks(
        status: status,
        priority: priority,
        search: search,
        page: page,
        perPage: perPage,
      );
      return Right<Failure, TaskPageEntity>(taskPage);
    } on Failure catch (failure) {
      return Left<Failure, TaskPageEntity>(failure);
    } on Exception catch (exception) {
      return Left<Failure, TaskPageEntity>(ServerFailure(exception.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> getTask(String id) async {
    try {
      return Right<Failure, TaskEntity>(await _dataSource.getTask(id));
    } on Failure catch (failure) {
      return Left<Failure, TaskEntity>(failure);
    } on Exception catch (exception) {
      return Left<Failure, TaskEntity>(ServerFailure(exception.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createTask({
    required String title,
    required DateTime dueAt,
    required TaskPriority priority,
    String? description,
    String? team,
  }) async {
    try {
      await _dataSource.createTask(
        TaskCreateRequestModel(
          title: title,
          dueAt: dueAt,
          priority: priority,
          description: description,
          team: team,
        ),
      );
      return const Right<Failure, void>(null);
    } on Failure catch (failure) {
      return Left<Failure, void>(failure);
    } on Exception catch (exception) {
      return Left<Failure, void>(ServerFailure(exception.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateTaskStatus(
    String id,
    TaskStatus status,
  ) async {
    try {
      await _dataSource.updateTaskStatus(id, status);
      return const Right<Failure, void>(null);
    } on Failure catch (failure) {
      return Left<Failure, void>(failure);
    } on Exception catch (exception) {
      return Left<Failure, void>(ServerFailure(exception.toString()));
    }
  }
}
