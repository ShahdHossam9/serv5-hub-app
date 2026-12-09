enum TaskStatus { pending, inProgress, completed, cancelled }

enum TaskPriority { low, medium, high, urgent }

class TaskEntity {
  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.team,
    required this.dueAt,
    required this.priority,
    required this.status,
    required this.assignedBy,
    required this.createdAt,
    this.assignedTo,
    this.startedAt,
    this.completedAt,
    this.progress = 0,
    this.uuid,
    this.isOverdue = false,
    this.statusLabel,
    this.priorityLabel,
    this.teamId,
  });

  final String id;
  final String title;
  final String description;
  final String team;
  final DateTime dueAt;
  final TaskPriority priority;
  final TaskStatus status;
  final String assignedBy;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final double progress;
  final String? uuid;
  final bool isOverdue;
  final String? statusLabel;
  final String? priorityLabel;
  final String? teamId;

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? team,
    DateTime? dueAt,
    TaskPriority? priority,
    TaskStatus? status,
    String? assignedBy,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    double? progress,
    String? uuid,
    bool? isOverdue,
    String? statusLabel,
    String? priorityLabel,
    String? teamId,
    bool clearStartedAt = false,
    bool clearCompletedAt = false,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      team: team ?? this.team,
      dueAt: dueAt ?? this.dueAt,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedBy: assignedBy ?? this.assignedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      startedAt: clearStartedAt ? null : startedAt ?? this.startedAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
      uuid: uuid ?? this.uuid,
      isOverdue: isOverdue ?? this.isOverdue,
      statusLabel: statusLabel ?? this.statusLabel,
      priorityLabel: priorityLabel ?? this.priorityLabel,
      teamId: teamId ?? this.teamId,
    );
  }
}
