import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/get_task_usecase.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:serv5_hub/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/task_details_cubit.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/tasks_cubit.dart';
import 'package:serv5_hub/features/tasks/presentation/manager/tasks_state.dart';

import '../../fake_tasks_repository.dart';

void main() {
  late FakeTasksRepository repository;
  late GetTasksUseCase getTasks;
  late GetTaskUseCase getTask;
  late CreateTaskUseCase createTask;
  late UpdateTaskUseCase updateTask;

  setUp(() {
    repository = FakeTasksRepository(tasks: _tasks(18));
    getTasks = GetTasksUseCase(repository);
    getTask = GetTaskUseCase(repository);
    createTask = CreateTaskUseCase(repository);
    updateTask = UpdateTaskUseCase(repository);
  });

  test('loads server pages, filters, and searches tasks', () async {
    final TasksCubit cubit = TasksCubit(
      getTasksUseCase: getTasks,
      createTaskUseCase: createTask,
    );
    addTearDown(cubit.close);

    await cubit.loadTasks();
    expect(cubit.state.tasks, hasLength(15));
    expect(cubit.state.total, 18);
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadTasks(reset: false);
    expect(cubit.state.tasks, hasLength(18));
    expect(cubit.state.hasMore, isFalse);

    await cubit.selectFilter(TaskFilter.pending);
    expect(cubit.state.tasks, isNotEmpty);
    expect(
      cubit.state.tasks.every(
        (TaskEntity task) => task.status == TaskStatus.pending,
      ),
      isTrue,
    );

    await cubit.selectPriorityFilter(TaskPriorityFilter.high);
    expect(
      cubit.state.tasks.every(
        (TaskEntity task) => task.priority == TaskPriority.high,
      ),
      isTrue,
    );

    await cubit.selectFilter(TaskFilter.all);
    await cubit.selectPriorityFilter(TaskPriorityFilter.all);
    await cubit.setSearch('Task 17');
    expect(cubit.state.total, 1);
    expect(cubit.state.tasks.single.title, 'Task 17');
  });

  test('creates a task and advances task status through the API', () async {
    final TasksCubit cubit = TasksCubit(
      getTasksUseCase: getTasks,
      createTaskUseCase: createTask,
    );
    addTearDown(cubit.close);
    await cubit.loadTasks();

    final bool created = await cubit.createTask(
      title: 'Prepare welcome packs',
      description: 'Pack new employee materials',
      team: 'People team',
      dueAt: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.medium,
      assigneeIds: <int>[4],
    );
    expect(created, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.total, 19);

    final TaskDetailsCubit detailsCubit = TaskDetailsCubit(
      getTaskUseCase: getTask,
      updateTaskUseCase: updateTask,
    );
    addTearDown(detailsCubit.close);
    await detailsCubit.loadTask('task-0');

    final TaskEntity? completed = await detailsCubit.advanceStatus();
    expect(completed?.status, TaskStatus.completed);
    expect(completed?.completedAt, isNotNull);
    expect(completed?.progress, 1);

    final TaskEntity? reopened = await detailsCubit.advanceStatus();
    expect(reopened?.status, TaskStatus.inProgress);
    expect(reopened?.completedAt, isNull);
  });
}

List<TaskEntity> _tasks(int count) {
  return List<TaskEntity>.generate(count, (int index) {
    final int number = index + 1;
    return TaskEntity(
      id: 'task-$index',
      title: 'Task $number',
      description: 'Description $number',
      team: 'Team $number',
      dueAt: DateTime.now().add(Duration(days: number)),
      priority: TaskPriority.values[number % TaskPriority.values.length],
      status: TaskStatus.values[number % TaskStatus.values.length],
      assignedBy: 'Omar',
      assignedTo: 'You',
      createdAt: DateTime.now(),
      progress: 0,
    );
  });
}
