import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import 'tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  TasksCubit({required this._getTasksUseCase, required this._createTaskUseCase})
    : super(const TasksState());

  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;

  Future<void> loadTasks() async {
    emit(state.copyWith(isLoading: true, clearErrorMessage: true));
    try {
      final List<TaskEntity> tasks = await _getTasksUseCase();
      if (!isClosed) {
        emit(state.copyWith(tasks: tasks, isLoading: false));
      }
    } on Exception catch (exception) {
      if (!isClosed) {
        emit(
          state.copyWith(isLoading: false, errorMessage: exception.toString()),
        );
      }
    }
  }

  void selectFilter(TaskFilter filter) {
    if (filter != state.filter) emit(state.copyWith(filter: filter));
  }

  Future<TaskEntity?> createTask({
    required String title,
    required String description,
    required String team,
    required DateTime dueAt,
    required TaskPriority priority,
  }) async {
    final DateTime now = DateTime.now();
    final TaskEntity task = TaskEntity(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      description: description.trim(),
      team: team.trim(),
      dueAt: dueAt,
      priority: priority,
      status: TaskStatus.pending,
      assignedBy: 'Omar',
      createdAt: now,
    );
    try {
      await _createTaskUseCase(task);
      if (!isClosed) {
        emit(
          state.copyWith(
            tasks: <TaskEntity>[task, ...state.tasks],
            clearErrorMessage: true,
          ),
        );
      }
      return task;
    } on Exception catch (exception) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: exception.toString()));
      }
      return null;
    }
  }
}
