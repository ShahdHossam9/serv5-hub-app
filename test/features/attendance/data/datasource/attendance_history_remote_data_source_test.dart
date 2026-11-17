import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/attendance/data/datasource/attendance_history_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('requests history with month and status filters', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        sentRequests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _historyResponse,
          ),
        );
      },
    );

    final page = await AttendanceHistoryRemoteDataSourceImpl(apiService)
        .getHistory(month: '2026-11', status: 'present', languageCode: 'en');

    expect(sentRequests.single.method, 'GET');
    expect(sentRequests.single.path, ApisEndpoints.attendanceHistory);
    expect(sentRequests.single.queryParameters, <String, dynamic>{
      'month': '2026-11',
      'status': 'present',
    });
    expect(sentRequests.single.headers['Authorization'], 'Bearer test-token');
    expect(sentRequests.single.headers['Accept-Language'], 'en');
    expect(page.header.selectedMonthKey, '2026-11');
    expect(page.previousDays.single.status, 'present');
    expect(page.statistics.totalDays, 16);
  });

  test('supports documented alternative date and range filters', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        sentRequests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _historyResponse,
          ),
        );
      },
    );

    await AttendanceHistoryRemoteDataSourceImpl(apiService).getHistory(
      month: '11',
      year: 2026,
      from: '2026-11-01',
      to: '2026-11-30',
      date: '2026-11-11',
      languageCode: 'ar',
    );

    expect(sentRequests.single.queryParameters, <String, dynamic>{
      'month': '11',
      'year': 2026,
      'from': '2026-11-01',
      'to': '2026-11-30',
      'date': '2026-11-11',
    });
    expect(sentRequests.single.headers['Accept-Language'], 'ar');
  });

  test('does not send the all status filter', () async {
    final List<RequestOptions> sentRequests = <RequestOptions>[];
    final ApiService apiService = await _apiService(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        sentRequests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _historyResponse,
          ),
        );
      },
    );

    await AttendanceHistoryRemoteDataSourceImpl(apiService)
        .getHistory(status: 'all', languageCode: 'en');

    expect(sentRequests.single.queryParameters, isEmpty);
  });

  test('throws the mapped server failure', () async {
    final ApiService apiService = await _apiService(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: <String, dynamic>{
              'success': false,
              'message': 'History unavailable.',
            },
          ),
        );
      },
    );

    expect(
      () =>
          AttendanceHistoryRemoteDataSourceImpl(apiService)
              .getHistory(languageCode: 'en'),
      throwsA(
        isA<ServerFailure>().having(
          (ServerFailure failure) => failure.errorMessage,
          'message',
          'History unavailable.',
        ),
      ),
    );
  });
}

Future<ApiService> _apiService({
  required void Function(RequestOptions, RequestInterceptorHandler) onRequest,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    StorageKeys.locale: 'ar',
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
  apiService.dio.interceptors.add(InterceptorsWrapper(onRequest: onRequest));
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

const Map<String, dynamic> _historyResponse = <String, dynamic>{
  'success': true,
  'message': 'Data retrieved successfully.',
  'data': <String, dynamic>{
    'header': <String, dynamic>{
      'section_title': 'Previous days',
      'selected_month': 'November 2026',
      'selected_month_key': '2026-11',
    },
    'available_months': <dynamic>[
      <String, dynamic>{
        'key': '2026-11',
        'label': 'November 2026',
        'label_ar': 'نوفمبر 2026',
      },
    ],
    'previous_days': <dynamic>[
      <String, dynamic>{
        'date': '2026-11-11',
        'day_date_label': 'Wednesday, 11 Nov',
        'time_range': '08:58 AM - 05:02 PM',
        'duration_label': '8h 04m',
        'status': 'present',
        'status_label': 'Present',
        'status_color': '#10B981',
        'status_bg': '#D1FAE5',
        'is_off': false,
        'check_in': '08:58 AM',
        'check_out': '05:02 PM',
      },
    ],
    'statistics': <String, dynamic>{
      'total_days': 16,
      'present_days': 3,
      'total_work_hours': 16.2,
    },
  },
};
