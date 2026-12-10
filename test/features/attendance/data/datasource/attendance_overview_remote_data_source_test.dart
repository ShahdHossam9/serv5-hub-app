import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/attendance/data/datasource/attendance_overview_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sends the documented all employee query and auth headers', () async {
    final requests = <RequestOptions>[];
    final api = await _apiService((options, handler) {
      requests.add(options);
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: _emptyResponse,
        ),
      );
    });
    await AttendanceOverviewRemoteDataSourceImpl(api).getOverview(
      fromDate: '2026-12-01',
      toDate: '2026-12-09',
      status: 'all',
      page: 1,
      perPage: 15,
      languageCode: 'ar',
    );
    expect(requests.single.path, ApisEndpoints.attendanceOverview);
    expect(requests.single.queryParameters, <String, dynamic>{
      'from_date': '2026-12-01',
      'to_date': '2026-12-09',
      'status': 'all',
      'page': 1,
      'per_page': 15,
    });
    expect(requests.single.headers['Authorization'], 'Bearer test-token');
    expect(requests.single.headers['Accept-Language'], 'ar');
  });

  test(
    'sends employee id and omits all employee pagination parameters',
    () async {
      final requests = <RequestOptions>[];
      final api = await _apiService((options, handler) {
        requests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _emptyResponse,
          ),
        );
      });
      await AttendanceOverviewRemoteDataSourceImpl(api).getOverview(
        fromDate: '2026-12-01',
        toDate: '2026-12-09',
        employeeId: 4,
        languageCode: 'ar',
      );
      expect(requests.single.queryParameters, <String, dynamic>{
        'employee_id': 4,
        'from_date': '2026-12-01',
        'to_date': '2026-12-09',
        'status': 'all',
      });
    },
  );

  test('retries a 500 exactly once', () async {
    var calls = 0;
    final api = await _apiService((options, handler) {
      calls++;
      if (calls == 1) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 500,
              data: 'Server Error',
            ),
          ),
        );
      } else {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _emptyResponse,
          ),
        );
      }
    });
    await AttendanceOverviewRemoteDataSourceImpl(api).getOverview(
      fromDate: '2026-12-01',
      toDate: '2026-12-09',
      languageCode: 'ar',
    );
    expect(calls, 2);
  });
}

Future<ApiService> _apiService(
  void Function(RequestOptions, RequestInterceptorHandler) onRequest,
) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    StorageKeys.locale: 'ar',
  });
  final preferences = await SharedPreferences.getInstance();
  final api = await ApiService.create(
    SharedPrefsHelper(sharedPreferences: preferences),
    tokenStorageService: _TestTokenStorage(),
    customDio: Dio(BaseOptions(baseUrl: ApisEndpoints.baseUrl)),
    enableLogger: false,
  );
  api.dio.interceptors.add(InterceptorsWrapper(onRequest: onRequest));
  return api;
}

class _TestTokenStorage extends TokenStorageService {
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

const Map<String, dynamic> _emptyResponse = <String, dynamic>{
  'success': true,
  'message': 'Attendance overview retrieved successfully.',
  'data': <dynamic>[],
  'summary': <String, dynamic>{},
  'meta': <String, dynamic>{
    'pagination': <String, dynamic>{},
    'filters': <String, dynamic>{},
  },
};
