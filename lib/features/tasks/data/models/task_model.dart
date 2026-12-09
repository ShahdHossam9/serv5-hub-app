import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.description,
    required super.team,
    required super.dueAt,
    required super.priority,
    required super.status,
    required super.assignedBy,
    required super.createdAt,
    super.assignedTo,
    super.startedAt,
    super.completedAt,
    super.progress,
    super.uuid,
    super.isOverdue,
    super.statusLabel,
    super.priorityLabel,
    super.teamId,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final DateTime? dueAt = _dateTimeValue(json['due_at'] ?? json['due_date']);
    final DateTime createdAt =
        _dateTimeValue(json['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final String? id = _stringValue(json['id']);
    final String? title = _stringValue(json['title']);

    if (id == null || title == null || dueAt == null) {
      throw const FormatException('Invalid task response.');
    }

    return TaskModel(
      id: id,
      title: title,
      description: _stringValue(json['description']) ?? '',
      team: _stringValue(json['team']) ?? '',
      dueAt: dueAt,
      priority: _priorityValue(json['priority']),
      status: _statusValue(json['status']),
      assignedBy: _personName(json['assigned_by']) ?? '',
      assignedTo: _personName(json['assigned_to']),
      createdAt: createdAt,
      startedAt: _dateTimeValue(json['started_at']),
      completedAt: _dateTimeValue(json['completed_at']),
      progress: _doubleValue(json['progress']) ?? 0,
      uuid: _stringValue(json['uuid']),
      isOverdue: json['is_overdue'] == true,
      statusLabel: _stringValue(json['status_label']),
      priorityLabel: _stringValue(json['priority_label']),
      teamId: _stringValue(json['team_id']),
    );
  }

  factory TaskModel.fromEntity(TaskEntity task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      team: task.team,
      dueAt: task.dueAt,
      priority: task.priority,
      status: task.status,
      assignedBy: task.assignedBy,
      assignedTo: task.assignedTo,
      createdAt: task.createdAt,
      startedAt: task.startedAt,
      completedAt: task.completedAt,
      progress: task.progress,
      uuid: task.uuid,
      isOverdue: task.isOverdue,
      statusLabel: task.statusLabel,
      priorityLabel: task.priorityLabel,
      teamId: task.teamId,
    );
  }

  TaskEntity toEntity() => TaskEntity(
    id: id,
    title: title,
    description: description,
    team: team,
    dueAt: dueAt,
    priority: priority,
    status: status,
    assignedBy: assignedBy,
    assignedTo: assignedTo,
    createdAt: createdAt,
    startedAt: startedAt,
    completedAt: completedAt,
    progress: progress,
    uuid: uuid,
    isOverdue: isOverdue,
    statusLabel: statusLabel,
    priorityLabel: priorityLabel,
    teamId: teamId,
  );
}

TaskPriority _priorityValue(dynamic value) {
  return switch (_stringValue(value)) {
    'low' => TaskPriority.low,
    'medium' => TaskPriority.medium,
    'high' => TaskPriority.high,
    'urgent' => TaskPriority.urgent,
    _ => TaskPriority.medium,
  };
}

TaskStatus _statusValue(dynamic value) {
  return switch (_stringValue(value)) {
    'in_progress' => TaskStatus.inProgress,
    'completed' => TaskStatus.completed,
    'cancelled' => TaskStatus.cancelled,
    _ => TaskStatus.pending,
  };
}

String? _personName(dynamic value) {
  if (value is! Map) return null;
  return _stringValue(value['name']);
}

String? _stringValue(dynamic value) {
  if (value is String) return value;
  if (value is num) return value.toString();
  return null;
}

DateTime? _dateTimeValue(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

double? _doubleValue(dynamic value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}
