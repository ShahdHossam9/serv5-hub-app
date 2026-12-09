import '../../domain/entities/task_entity.dart';

class TaskCreateRequestModel {
  const TaskCreateRequestModel({
    required this.title,
    required this.dueAt,
    required this.priority,
    this.description,
    this.team,
    this.teamId,
    required this.assigneeIds,
  });

  final String title;
  final String? description;
  final String? team;
  final String? teamId;
  final List<int> assigneeIds;
  final DateTime dueAt;
  final TaskPriority priority;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'due_date': _formatDueDate(dueAt),
    'priority': priority.name,
    'assignee_ids': assigneeIds,
    if (description != null && description!.isNotEmpty)
      'description': description,
    if (team != null && team!.isNotEmpty) 'team': team,
    if (teamId != null && teamId!.isNotEmpty)
      'team_id': int.tryParse(teamId!) ?? teamId,
  };

  static String _formatDueDate(DateTime value) {
    final String date =
        '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
    final String time =
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}:'
        '${value.second.toString().padLeft(2, '0')}';
    return '$date $time';
  }
}
