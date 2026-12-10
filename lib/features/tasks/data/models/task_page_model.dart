import '../../domain/entities/task_page_entity.dart';
import 'task_model.dart';

class TaskPageModel {
  const TaskPageModel(this.page);

  factory TaskPageModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> data = json['data'] is List
        ? json['data'] as List<dynamic>
        : <dynamic>[];
    final Map<String, dynamic> meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : <String, dynamic>{};
    final Map<String, dynamic> pagination = json['pagination'] is Map
        ? Map<String, dynamic>.from(json['pagination'] as Map)
        : meta['pagination'] is Map
        ? Map<String, dynamic>.from(meta['pagination'] as Map)
        : <String, dynamic>{};

    final List<TaskModel> tasks = data
        .whereType<Map>()
        .map((Map item) => TaskModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    return TaskPageModel(
      TaskPageEntity(
        tasks: tasks.map((TaskModel task) => task.toEntity()).toList(),
        currentPage: _integerValue(pagination['current_page']) ?? 1,
        lastPage: _integerValue(pagination['last_page']) ?? 1,
        perPage: _integerValue(pagination['per_page']) ?? tasks.length,
        total: _integerValue(pagination['total']) ?? tasks.length,
      ),
    );
  }

  final TaskPageEntity page;

  TaskPageEntity toEntity() => page;
}

int? _integerValue(dynamic value) {
  if (value is num) return value.toInt();
  return value is String ? int.tryParse(value) : null;
}
