import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/tasks/data/datasource/tasks_remote_data_source.dart';
import 'package:serv5_hub/features/tasks/data/models/task_create_request_model.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads tasks with documented filters and pagination', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      response: _tasksResponse,
      sentRequests: sentRequests,
    );

    final page = await TasksRemoteDataSourceImpl(apiService).getTasks(
      status: 'in_progress',
      priority: 'high',
      search: ' payroll ',
      page: 2,
      perPage: 15,
    );

    expect(sentRequests.single.method, 'GET');
    expect(sentRequests.single.path, ApisEndpoints.tasks);
    expect(sentRequests.single.queryParameters, <String, dynamic>{
      'status': 'in_progress',
      'priority': 'high',
      'search': 'payroll',
      'page': 2,
      'per_page': 15,
    });
    expect(sentRequests.single.headers['Authorization'], 'Bearer test-token');
    expect(page.tasks.single.status, TaskStatus.inProgress);
    expect(page.tasks.single.priority, TaskPriority.high);
    expect(page.tasks.single.progress, 0.5);
    expect(page.currentPage, 2);
    expect(page.lastPage, 3);
    expect(page.total, 31);
  });

  test('creates a task with only documented payload fields', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      response: null,
      sentRequests: sentRequests,
      statusCode: 201,
    );
    final DateTime dueAt = DateTime(2026, 11, 20, 16);

    await TasksRemoteDataSourceImpl(apiService).createTask(
      TaskCreateRequestModel(
        title: 'Prepare report',
        description: 'Monthly report',
        team: 'Finance',
        dueAt: dueAt,
        priority: TaskPriority.urgent,
      ),
    );

    expect(sentRequests.single.method, 'POST');
    expect(sentRequests.single.path, ApisEndpoints.tasks);
    expect(sentRequests.single.data, <String, dynamic>{
      'title': 'Prepare report',
      'due_at': dueAt.toIso8601String(),
      'priority': 'urgent',
      'description': 'Monthly report',
      'team': 'Finance',
    });
  });

  test('updates task status through the documented endpoint', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      response: <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{'id': 7, 'status': 'completed'},
      },
      sentRequests: sentRequests,
    );

    await TasksRemoteDataSourceImpl(apiService)
        .updateTaskStatus('7', TaskStatus.completed);

    expect(sentRequests.single.method, 'PATCH');
    expect(sentRequests.single.path, 'tasks/7/status');
    expect(sentRequests.single.data, <String, dynamic>{'status': 'completed'});
  });

  test('throws the mapped server failure', () async {
    final ApiService apiService = await _apiService(
      response: <String, dynamic>{
        'success': false,
        'message': 'Tasks unavailable.',
      },
      sentRequests: <RequestOptions>[],
    );

    expect(
      () =>
          TasksRemoteDataSourceImpl(apiService).getTasks(page: 1, perPage: 15),
      throwsA(
        isA<ServerFailure>().having(
          (ServerFailure failure) => failure.errorMessage,
          'message',
          'Tasks unavailable.',
        ),
      ),
    );
  });
}

Future<ApiService> _apiService({
  required Map<String, dynamic>? response,
  required List<RequestOptions> sentRequests,
  int statusCode = 200,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    StorageKeys.locale: 'en',
  });
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final ApiService apiService = await ApiService.create(
    SharedPrefsHelper(sharedPreferences: preferences),
    tokenStorageService: _TestTokenStorageService(),
    customDio: Dio(
      BaseOptions(
        baseUrl: ApisEndpoints.baseUrl,
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    ),
    enableLogger: false,
  );
  apiService.dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        sentRequests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            data: response,
          ),
        );
      },
    ),
  );
  return apiService;
}

class _TestTokenStorageService extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async => 'test-token';

  @override
  Future<bool> isAccessTokenExpired({
    Duration clockSkew = const Duration(seconds: 15),
  }) async => false;

  @override
  Future<bool> hasRefreshToken() async => false;

  @override
  Future<String?> getVisitorToken() async => null;
}

const Map<String, dynamic> _tasksResponse = <String, dynamic>{
  'success': true,
  'message': 'Tasks retrieved successfully.',
  'data': <dynamic>[
    <String, dynamic>{
      'id': 7,
      'uuid': 'task-uuid',
      'title': 'Prepare monthly payroll report',
      'description': 'Review payroll',
      'team': 'Finance',
      'due_at': '2026-11-20T16:00:00+02:00',
      'priority': 'high',
      'status': 'in_progress',
      'progress': 0.5,
      'assigned_by': <String, dynamic>{'id': 1, 'name': 'Omar'},
      'assigned_to': <String, dynamic>{'id': 2, 'name': 'Ali'},
      'created_at': '2026-11-10T09:00:00+02:00',
      'started_at': '2026-11-11T09:00:00+02:00',
      'completed_at': null,
    },
  ],
  'meta': <String, dynamic>{
    'pagination': <String, dynamic>{
      'current_page': 2,
      'last_page': 3,
      'per_page': 15,
      'total': 31,
    },
  },
};
