import 'package:dartz/dartz.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_page_entity.dart';
import 'package:serv5_hub/features/tasks/domain/repo/tasks_repository.dart';

class FakeTasksRepository implements TasksRepository {
  FakeTasksRepository({List<TaskEntity>? tasks})
    : _tasks = <TaskEntity>[...?tasks];

  final List<TaskEntity> _tasks;
  int _nextId = 1;

  @override
  Future<Either<Failure, TaskPageEntity>> getTasks({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
    String? teamId,
  }) async {
    Iterable<TaskEntity> filtered = _tasks;
    if (status != null) {
      final TaskStatus? parsedStatus = switch (status) {
        'pending' => TaskStatus.pending,
        'in_progress' => TaskStatus.inProgress,
        'completed' => TaskStatus.completed,
        'cancelled' => TaskStatus.cancelled,
        _ => null,
      };
      filtered = filtered.where(
        (TaskEntity task) => task.status == parsedStatus,
      );
    }
    if (priority != null) {
      filtered = filtered.where(
        (TaskEntity task) => task.priority.name == priority,
      );
    }
    if (search != null && search.isNotEmpty) {
      final String query = search.toLowerCase();
      filtered = filtered.where(
        (TaskEntity task) =>
            task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query),
      );
    }

    final List<TaskEntity> all = filtered.toList();
    final int start = (page - 1) * perPage;
    final int end = (start + perPage).clamp(0, all.length);
    final List<TaskEntity> items = start >= all.length
        ? <TaskEntity>[]
        : all.sublist(start, end);

    return Right<Failure, TaskPageEntity>(
      TaskPageEntity(
        tasks: items,
        currentPage: page,
        lastPage: all.isEmpty ? 1 : (all.length / perPage).ceil(),
        perPage: perPage,
        total: all.length,
      ),
    );
  }

  @override
  Future<Either<Failure, TaskEntity>> getTask(String id) async {
    for (final TaskEntity task in _tasks) {
      if (task.id == id) return Right<Failure, TaskEntity>(task);
    }
    return const Left<Failure, TaskEntity>(ServerFailure('Task not found.'));
  }

  @override
  Future<Either<Failure, void>> createTask({
    required String title,
    required DateTime dueAt,
    required TaskPriority priority,
    String? description,
    String? team,
    String? teamId,
    required List<int> assigneeIds,
  }) async {
    _tasks.insert(
      0,
      TaskEntity(
        id: 'task-${_nextId++}',
        title: title,
        description: description ?? '',
        team: team ?? '',
        dueAt: dueAt,
        priority: priority,
        status: TaskStatus.pending,
        assignedBy: 'Omar',
        assignedTo: 'You',
        createdAt: DateTime.now(),
      ),
    );
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, void>> updateTaskStatus(
    String id,
    TaskStatus status,
  ) async {
    final int index = _tasks.indexWhere((TaskEntity task) => task.id == id);
    if (index == -1) {
      return const Left<Failure, void>(ServerFailure('Task not found.'));
    }

    final TaskEntity current = _tasks[index];
    _tasks[index] = current.copyWith(
      status: status,
      progress: switch (status) {
        TaskStatus.pending => 0,
        TaskStatus.inProgress => 0.5,
        TaskStatus.completed => 1,
        TaskStatus.cancelled => current.progress,
      },
      startedAt: status == TaskStatus.pending
          ? null
          : current.startedAt ?? DateTime.now(),
      completedAt: status == TaskStatus.completed ? DateTime.now() : null,
      clearStartedAt: status == TaskStatus.pending,
      clearCompletedAt: status != TaskStatus.completed,
    );
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, void>> reassignAbsentTasks(
    String employeeId, {
    String? reason,
  }) async => const Right<Failure, void>(null);
}
