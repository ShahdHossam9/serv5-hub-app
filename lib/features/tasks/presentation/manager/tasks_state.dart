import '../../domain/entities/task_entity.dart';

enum TaskFilter { all, pending, inProgress, completed }

class TasksState {
  const TasksState({
    this.tasks = const <TaskEntity>[],
    this.filter = TaskFilter.all,
    this.isLoading = true,
    this.errorMessage,
  });

  final List<TaskEntity> tasks;
  final TaskFilter filter;
  final bool isLoading;
  final String? errorMessage;

  List<TaskEntity> get visibleTasks => tasks.where((TaskEntity task) {
    return switch (filter) {
      TaskFilter.all => true,
      TaskFilter.pending => task.status == TaskStatus.pending,
      TaskFilter.inProgress => task.status == TaskStatus.inProgress,
      TaskFilter.completed => task.status == TaskStatus.completed,
    };
  }).toList();

  int get openCount => tasks.length;

  int get dueSoonCount {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = now.add(const Duration(days: 1));
    return tasks
        .where(
          (TaskEntity task) =>
              task.status != TaskStatus.completed &&
              task.dueAt.isBefore(tomorrow),
        )
        .length;
  }

  TasksState copyWith({
    List<TaskEntity>? tasks,
    TaskFilter? filter,
    bool? isLoading,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
