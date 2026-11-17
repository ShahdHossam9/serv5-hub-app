import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import 'task_details_state.dart';

class TaskDetailsCubit extends Cubit<TaskDetailsState> {
  TaskDetailsCubit({
    required this._getTasksUseCase,
    required this._updateTaskUseCase,
  }) : super(const TaskDetailsState());

  final GetTasksUseCase _getTasksUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;

  Future<void> loadTask(String id) async {
    try {
      final List<TaskEntity> tasks = await _getTasksUseCase();
      final TaskEntity? task = tasks
          .where((TaskEntity task) => task.id == id)
          .firstOrNull;
      if (isClosed) return;
      if (task == null) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Task $id was not found.',
          ),
        );
        return;
      }
      emit(state.copyWith(task: task, isLoading: false));
    } on Exception catch (exception) {
      if (!isClosed) {
        emit(
          state.copyWith(isLoading: false, errorMessage: exception.toString()),
        );
      }
    }
  }

  Future<TaskEntity?> advanceStatus() async {
    final TaskEntity? current = state.task;
    if (current == null || state.isSaving) return null;

    final DateTime now = DateTime.now();
    final TaskEntity updated = switch (current.status) {
      TaskStatus.pending => current.copyWith(
        status: TaskStatus.inProgress,
        startedAt: now,
        progress: 0.1,
      ),
      TaskStatus.inProgress => current.copyWith(
        status: TaskStatus.completed,
        completedAt: now,
        progress: 1,
      ),
      TaskStatus.completed => current.copyWith(
        status: TaskStatus.inProgress,
        startedAt: current.startedAt ?? now,
        clearCompletedAt: true,
        progress: 0.65,
      ),
    };

    emit(state.copyWith(isSaving: true, clearErrorMessage: true));
    try {
      await _updateTaskUseCase(updated);
      if (isClosed) return null;
      emit(state.copyWith(task: updated, isSaving: false));
      return updated;
    } on Exception catch (exception) {
      if (!isClosed) {
        emit(
          state.copyWith(isSaving: false, errorMessage: exception.toString()),
        );
      }
      return null;
    }
  }
}
