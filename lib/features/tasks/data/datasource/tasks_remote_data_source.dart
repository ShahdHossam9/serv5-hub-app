import '../../../../core/failure/failures.dart';
import '../../../../core/network/api_end_points.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_page_entity.dart';
import '../models/task_create_request_model.dart';
import '../models/task_model.dart';
import '../models/task_page_model.dart';

abstract class TasksRemoteDataSource {
  Future<TaskPageEntity> getTasks({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
    String? teamId,
  });

  Future<TaskEntity> getTask(String id);

  Future<void> createTask(TaskCreateRequestModel request);

  Future<void> updateTaskStatus(String id, TaskStatus status);

  Future<void> reassignAbsentTasks(String employeeId, {String? reason});
}

class TasksRemoteDataSourceImpl implements TasksRemoteDataSource {
  const TasksRemoteDataSourceImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<TaskPageEntity> getTasks({
    String? status,
    String? priority,
    String? search,
    required int page,
    required int perPage,
    String? teamId,
  }) async {
    final Map<String, dynamic> queryParameters = <String, dynamic>{
      'status': status == null || status.isEmpty ? 'all' : status,
      'priority': priority == null || priority.isEmpty ? 'all' : priority,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'page': page,
      'per_page': perPage,
      if (teamId != null && teamId.trim().isNotEmpty) 'team_id': teamId,
    };

    final result = await _apiService.get(
      urlEndPoint: ApisEndpoints.tasks,
      queryParameters: queryParameters,
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      final Map<String, dynamic> json = _responseMap(response);
      _throwIfFailed(json, 'Unable to load tasks.');
      try {
        return TaskPageModel.fromJson(json).toEntity();
      } on FormatException {
        throw const ServerFailure('Invalid tasks response.');
      }
    });
  }

  @override
  Future<TaskEntity> getTask(String id) async {
    final result = await _apiService.get(
      urlEndPoint: ApisEndpoints.taskDetails(id),
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      final Map<String, dynamic> json = _responseMap(response);
      _throwIfFailed(json, 'Unable to load task details.');
      final dynamic data = json['data'];
      if (data is! Map) {
        throw const ServerFailure('Invalid task details response.');
      }
      try {
        return TaskModel.fromJson(Map<String, dynamic>.from(data)).toEntity();
      } on FormatException {
        throw const ServerFailure('Invalid task details response.');
      }
    });
  }

  @override
  Future<void> createTask(TaskCreateRequestModel request) async {
    final result = await _apiService.post(
      urlEndPoint: ApisEndpoints.tasks,
      data: request.toJson(),
    );

    result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is Map) {
        _throwIfFailed(_responseMap(response), 'Unable to create task.');
      }
    });
  }

  @override
  Future<void> updateTaskStatus(String id, TaskStatus status) async {
    final result = await _apiService.patch(
      urlEndPoint: ApisEndpoints.taskStatus(id),
      data: <String, dynamic>{'status': _statusValue(status)},
    );

    result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is Map) {
        _throwIfFailed(_responseMap(response), 'Unable to update task status.');
      }
    });
  }

  @override
  Future<void> reassignAbsentTasks(String employeeId, {String? reason}) async {
    final result = await _apiService.post(
      urlEndPoint: ApisEndpoints.reassignAbsentTasks(employeeId),
      data: reason == null || reason.trim().isEmpty
          ? null
          : <String, dynamic>{'reason': reason.trim()},
    );
    result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is Map) {
        _throwIfFailed(_responseMap(response), 'Unable to reassign tasks.');
      }
    });
  }
}

Map<String, dynamic> _responseMap(dynamic response) {
  if (response is! Map) {
    throw const ServerFailure('Invalid tasks response.');
  }
  return Map<String, dynamic>.from(response);
}

void _throwIfFailed(Map<String, dynamic> json, String fallbackMessage) {
  if (json['success'] != false) return;
  final String? message = json['message'] is String
      ? (json['message'] as String).trim()
      : null;
  throw ServerFailure(
    message == null || message.isEmpty ? fallbackMessage : message,
  );
}

String _statusValue(TaskStatus status) => switch (status) {
  TaskStatus.inProgress => 'in_progress',
  TaskStatus.completed => 'completed',
  TaskStatus.cancelled => 'cancelled',
  TaskStatus.pending => throw const ServerFailure(
    'Pending is not a valid task status update.',
  ),
};
