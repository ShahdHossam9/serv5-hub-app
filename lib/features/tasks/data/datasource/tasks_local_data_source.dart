import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';

abstract interface class TasksLocalDataSource {
  Future<List<TaskModel>> getTasks();

  Future<void> createTask(TaskModel task);

  Future<void> updateTask(TaskModel task);
}

class TasksLocalDataSourceImpl implements TasksLocalDataSource {
  TasksLocalDataSourceImpl() : _tasks = _initialTasks();

  final List<TaskModel> _tasks;

  @override
  Future<List<TaskModel>> getTasks() async =>
      List<TaskModel>.unmodifiable(_tasks);

  @override
  Future<void> createTask(TaskModel task) async {
    if (_tasks.any((TaskModel item) => item.id == task.id)) {
      throw StateError('A task with id ${task.id} already exists.');
    }
    _tasks.insert(0, task);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    final int index = _tasks.indexWhere((TaskModel item) => item.id == task.id);
    if (index < 0) {
      throw StateError('Task ${task.id} was not found.');
    }
    _tasks[index] = task;
  }

  static List<TaskModel> _initialTasks() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime createdAt = _mostRecentMonday(today);
    final DateTime thirdDueDate = DateTime(now.year, DateTime.may, 16, 10);

    return <TaskModel>[
      TaskModel(
        id: 'payroll-report',
        title: 'Prepare monthly payroll report',
        description: 'Update the May payroll summary and prepare it for the Finance Operations review.',
        team: 'Finance operations',
        dueAt: DateTime(now.year, now.month, now.day, 16),
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        assignedBy: 'Noura Al-Qahtani',
        createdAt: createdAt,
        startedAt: DateTime(now.year, now.month, now.day, 9, 20),
        progress: 0.65,
      ),
      TaskModel(
        id: 'onboarding-checklist',
        title: 'Review onboarding checklist',
        description: 'Verify new joiner documents',
        team: 'People team',
        dueAt: DateTime(now.year, now.month, now.day + 1, 9),
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        assignedBy: 'Noura Al-Qahtani',
        createdAt: createdAt,
      ),
      TaskModel(
        id: 'branch-supplies',
        title: 'Update branch supplies list',
        description: 'Confirm stock levels',
        team: 'Operations',
        dueAt: thirdDueDate,
        priority: TaskPriority.low,
        status: TaskStatus.completed,
        assignedBy: 'Noura Al-Qahtani',
        createdAt: createdAt,
        startedAt: createdAt.add(const Duration(hours: 1)),
        completedAt: createdAt.add(const Duration(hours: 2)),
        progress: 1,
      ),
    ];
  }

  static DateTime _mostRecentMonday(DateTime date) {
    final int daysSinceMonday = date.weekday - DateTime.monday;
    return date.subtract(Duration(days: daysSinceMonday));
  }
}
