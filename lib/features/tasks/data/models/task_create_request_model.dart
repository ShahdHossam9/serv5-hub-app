import '../../domain/entities/task_entity.dart';

class TaskCreateRequestModel {
  const TaskCreateRequestModel({
    required this.title,
    required this.dueAt,
    required this.priority,
    this.description,
    this.team,
  });

  final String title;
  final String? description;
  final String? team;
  final DateTime dueAt;
  final TaskPriority priority;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'due_at': dueAt.toIso8601String(),
    'priority': priority.name,
    if (description != null && description!.isNotEmpty)
      'description': description,
    if (team != null && team!.isNotEmpty) 'team': team,
  };
}
