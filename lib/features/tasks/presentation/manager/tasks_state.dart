import '../../domain/entities/task_entity.dart';

enum TaskFilter { all, pending, inProgress, completed, cancelled }

enum TaskPriorityFilter { all, low, medium, high, urgent }

class TasksState {
  const TasksState({
    this.tasks = const <TaskEntity>[],
    this.filter = TaskFilter.all,
    this.priorityFilter = TaskPriorityFilter.all,
    this.search = '',
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<TaskEntity> tasks;
  final TaskFilter filter;
  final TaskPriorityFilter priorityFilter;
  final String search;
  final int total;
  final int currentPage;
  final int lastPage;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  List<TaskEntity> get visibleTasks => tasks;

  int get openCount => total;

  bool get hasMore => currentPage < lastPage;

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
    TaskPriorityFilter? priorityFilter,
    String? search,
    int? total,
    int? currentPage,
    int? lastPage,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      priorityFilter: priorityFilter ?? this.priorityFilter,
      search: search ?? this.search,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
