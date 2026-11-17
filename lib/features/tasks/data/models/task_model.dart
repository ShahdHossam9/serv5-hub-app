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
    super.startedAt,
    super.completedAt,
    super.progress,
  });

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
      createdAt: task.createdAt,
      startedAt: task.startedAt,
      completedAt: task.completedAt,
      progress: task.progress,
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
    createdAt: createdAt,
    startedAt: startedAt,
    completedAt: completedAt,
    progress: progress,
  );
}
