import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/tasks/data/datasource/tasks_local_data_source.dart';
import 'package:serv5_hub/features/tasks/data/repo/tasks_repository_impl.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/task_details_cubit.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/tasks_cubit.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/tasks_state.dart';

void main() {
  late TasksRepositoryImpl repository;
  late GetTasksUseCase getTasks;
  late CreateTaskUseCase createTask;
  late UpdateTaskUseCase updateTask;

  setUp(() {
    repository = TasksRepositoryImpl(TasksLocalDataSourceImpl());
    getTasks = GetTasksUseCase(repository);
    createTask = CreateTaskUseCase(repository);
    updateTask = UpdateTaskUseCase(repository);
  });

  test('loads and filters tasks by status', () async {
    final TasksCubit cubit = TasksCubit(
      getTasksUseCase: getTasks,
      createTaskUseCase: createTask,
    );
    addTearDown(cubit.close);

    await cubit.loadTasks();
    expect(cubit.state.tasks, hasLength(3));
    expect(cubit.state.visibleTasks, hasLength(3));

    cubit.selectFilter(TaskFilter.pending);
    expect(cubit.state.visibleTasks, hasLength(1));
    expect(cubit.state.visibleTasks.single.status, TaskStatus.pending);
  });

  test('creates a pending task and advances task status both ways', () async {
    final TasksCubit cubit = TasksCubit(
      getTasksUseCase: getTasks,
      createTaskUseCase: createTask,
    );
    addTearDown(cubit.close);
    await cubit.loadTasks();

    final TaskEntity? created = await cubit.createTask(
      title: 'Prepare welcome packs',
      description: 'Pack new employee materials',
      team: 'People team',
      dueAt: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.medium,
    );
    expect(created?.status, TaskStatus.pending);
    expect(cubit.state.tasks, hasLength(4));

    final TaskDetailsCubit detailsCubit = TaskDetailsCubit(
      getTasksUseCase: getTasks,
      updateTaskUseCase: updateTask,
    );
    addTearDown(detailsCubit.close);
    await detailsCubit.loadTask('payroll-report');

    final TaskEntity? completed = await detailsCubit.advanceStatus();
    expect(completed?.status, TaskStatus.completed);
    expect(completed?.completedAt, isNotNull);

    final TaskEntity? reopened = await detailsCubit.advanceStatus();
    expect(reopened?.status, TaskStatus.inProgress);
    expect(reopened?.completedAt, isNull);

    final List<TaskEntity> persistedTasks = await getTasks();
    expect(
      persistedTasks
          .singleWhere((TaskEntity task) => task.id == 'payroll-report')
          .status,
      TaskStatus.inProgress,
    );
  });
}
