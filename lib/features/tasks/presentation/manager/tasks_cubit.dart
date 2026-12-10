import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_page_entity.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import 'tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  TasksCubit({required this._getTasksUseCase, required this._createTaskUseCase})
    : super(const TasksState());

  static const int _perPage = 15;

  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;

  Future<void> loadTasks({bool reset = true}) async {
    if (reset) {
      if (state.isLoading && state.tasks.isNotEmpty) return;
      emit(
        state.copyWith(
          isLoading: true,
          isLoadingMore: false,
          currentPage: 1,
          clearErrorMessage: true,
        ),
      );
    } else {
      if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
      emit(state.copyWith(isLoadingMore: true, clearErrorMessage: true));
    }

    final int page = reset ? 1 : state.currentPage + 1;
    final result = await _getTasksUseCase(
      status: _statusValue(state.filter),
      priority: _priorityValue(state.priorityFilter),
      search: state.search,
      page: page,
      perPage: _perPage,
      teamId: null,
    );
    if (isClosed) return;

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            errorMessage: failure.errorMessage,
          ),
        );
      },
      (TaskPageEntity taskPage) {
        emit(
          state.copyWith(
            tasks: reset
                ? taskPage.tasks
                : <TaskEntity>[...state.tasks, ...taskPage.tasks],
            total: taskPage.total,
            currentPage: taskPage.currentPage,
            lastPage: taskPage.lastPage,
            isLoading: false,
            isLoadingMore: false,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  Future<void> selectFilter(TaskFilter filter) async {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    await loadTasks();
  }

  Future<void> selectPriorityFilter(TaskPriorityFilter filter) async {
    if (filter == state.priorityFilter) return;
    emit(state.copyWith(priorityFilter: filter));
    await loadTasks();
  }

  Future<void> setSearch(String search) async {
    final String normalized = search.trim();
    if (normalized == state.search) return;
    emit(state.copyWith(search: normalized));
    await loadTasks();
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required String team,
    required DateTime dueAt,
    required TaskPriority priority,
    required List<int> assigneeIds,
    String? teamId,
  }) async {
    final result = await _createTaskUseCase(
      title: title.trim(),
      description: description.trim(),
      team: team.trim(),
      teamId: teamId,
      assigneeIds: assigneeIds,
      dueAt: dueAt,
      priority: priority,
    );
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        emit(state.copyWith(errorMessage: failure.errorMessage));
        return false;
      },
      (_) {
        loadTasks();
        return true;
      },
    );
  }
}

String? _statusValue(TaskFilter filter) => switch (filter) {
  TaskFilter.all => null,
  TaskFilter.pending => 'pending',
  TaskFilter.inProgress => 'in_progress',
  TaskFilter.completed => 'completed',
  TaskFilter.cancelled => 'cancelled',
};

String? _priorityValue(TaskPriorityFilter filter) => switch (filter) {
  TaskPriorityFilter.all => null,
  TaskPriorityFilter.low => 'low',
  TaskPriorityFilter.medium => 'medium',
  TaskPriorityFilter.high => 'high',
  TaskPriorityFilter.urgent => 'urgent',
};
