import 'task_entity.dart';

class TaskPageEntity {
  const TaskPageEntity({
    required this.tasks,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<TaskEntity> tasks;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}
