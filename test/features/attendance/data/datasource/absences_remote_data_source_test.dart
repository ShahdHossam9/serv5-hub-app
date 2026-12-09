import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/attendance/data/datasource/absences_remote_data_source.dart';
import 'package:serv5_hub/features/attendance/data/models/absence_page_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses absence records and top-level pagination metadata', () {
    final AbsencePageModel page = AbsencePageModel.fromJson(_response);
    expect(page.absences.single.employee.name, 'Shahd');
    expect(page.absences.single.employee.employeeNumber, 'EMP-0001');
    expect(page.absences.single.employee.branchName, 'Serv5 Mansoura HQ');
    expect(page.totalAbsences, 3);
    expect(page.currentPage, 1);
    expect(page.lastPage, 2);
    expect(page.filterDate, '2026-11-19');
  });

  test('handles empty data without nested data assumptions', () {
    final AbsencePageModel page = AbsencePageModel.fromJson(<String, dynamic>{
      'success': true,
      'data': <dynamic>[],
      'meta': <String, dynamic>{'total_absences': 0},
    });
    expect(page.absences, isEmpty);
    expect(page.totalAbsences, 0);
    expect(page.currentPage, 1);
  });

  test(
    'requests date, branch, pagination, language, and saved bearer token',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final SharedPrefsHelper prefs = SharedPrefsHelper(
        sharedPreferences: preferences,
      );
      final ApiService api = await ApiService.create(
        prefs,
        tokenStorageService: _MemoryTokenStorage(),
        customDio: Dio(BaseOptions(baseUrl: 'https://hub.example/api/v1/')),
        enableLogger: false,
      );
      RequestOptions? captured;
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                captured = options;
                handler.resolve(
                  Response<dynamic>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _response,
                  ),
                );
              },
        ),
      );

      await AbsencesRemoteDataSourceImpl(api).getAbsences(
        date: '2026-11-19',
        branchId: 1,
        page: 2,
        perPage: 15,
        languageCode: 'en',
      );

      expect(captured?.path, ApisEndpoints.attendanceAbsences);
      expect(captured?.queryParameters, <String, dynamic>{
        'date': '2026-11-19',
        'branch_id': 1,
        'page': 2,
        'per_page': 15,
      });
      expect(captured?.headers['Authorization'], 'Bearer absence-token');
      expect(captured?.headers['Accept-Language'], 'en');
    },
  );
}

class _MemoryTokenStorage extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async => 'absence-token';

  @override
  Future<String?> getVisitorToken() async => null;

  @override
  Future<bool> isAccessTokenExpired({
    Duration clockSkew = const Duration(seconds: 15),
  }) async => false;

  @override
  Future<bool> hasRefreshToken() async => false;
}

const Map<String, dynamic> _response = <String, dynamic>{
  'success': true,
  'message': 'Employee absences retrieved successfully.',
  'data': <dynamic>[
    <String, dynamic>{
      'id': 683119,
      'date': '2026-11-19',
      'status': 'absent',
      'employee': <String, dynamic>{
        'id': 2,
        'name': 'Shahd',
        'email': 'shahd@serv5.com',
        'employee_number': 'EMP-0001',
        'role': 'admin',
        'branch': <String, dynamic>{'id': 1, 'name': 'Serv5 Mansoura HQ'},
      },
    },
  ],
  'meta': <String, dynamic>{
    'total_absences': 3,
    'pagination': <String, dynamic>{
      'current_page': 1,
      'last_page': 2,
      'per_page': 15,
      'total': 3,
    },
    'filters': <String, dynamic>{'date': '2026-11-19'},
  },
};
