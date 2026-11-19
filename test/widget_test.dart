import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/app.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/navigation/app_routing.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/attendance/data/datasource/attendance_device_service.dart';
import 'package:serv5_hub/features/attendance/data/models/check_in_request_model.dart';
import 'package:serv5_hub/features/auth/presentation/view/forgot_password_view.dart';
import 'package:serv5_hub/features/auth/presentation/view/login_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App login and home flows work', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await getIt.reset();
    addTearDown(getIt.reset);
    await EasyLocalization.ensureInitialized();
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final SharedPrefsHelper prefsHelper = SharedPrefsHelper(
      sharedPreferences: preferences,
    );
    final _TestTokenStorageService tokenStorage = _TestTokenStorageService();
    getIt.registerSingleton<TokenStorageService>(tokenStorage);
    final AuthSessionManager sessionManager = AuthSessionManager(
      tokenStorage: tokenStorage,
      prefsHelper: prefsHelper,
    );
    getIt.registerSingleton<AuthSessionManager>(sessionManager);
    final ApiService apiService = await ApiService.create(
      prefsHelper,
      tokenStorageService: tokenStorage,
      sessionManager: sessionManager,
      customDio: Dio(
        BaseOptions(baseUrl: 'https://hub.serv5group.com/api/v1/'),
      ),
      enableLogger: false,
    );
    final List<RequestOptions> requests = <RequestOptions>[];
    bool hasCheckedIn = false;
    bool hasCheckedOut = false;
    apiService.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          requests.add(options);
          final Map<String, dynamic> responseData;
          if (options.path.endsWith('attendance/today')) {
            responseData = <String, dynamic>{
              'success': true,
              'message': 'Attendance status.',
              'data': hasCheckedIn
                  ? _attendanceData(checkedOut: hasCheckedOut)
                  : <String, dynamic>{},
            };
          } else if (options.path.endsWith('attendance/check-in')) {
            hasCheckedIn = true;
            responseData = _attendanceResponse(
              message: 'Attendance recorded successfully.',
              checkedOut: false,
            );
          } else if (options.path.endsWith('attendance/check-out')) {
            hasCheckedOut = true;
            responseData = _attendanceResponse(
              message: 'Attendance checked out successfully.',
              checkedOut: true,
            );
          } else {
            handler.reject(
              DioException(
                requestOptions: options,
                message: 'Unexpected test request: ${options.path}',
              ),
            );
            return;
          }
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: responseData,
            ),
          );
        },
      ),
    );
    getIt.registerSingleton<ApiService>(apiService);
    final _FakeAttendanceDeviceService deviceService =
        _FakeAttendanceDeviceService();
    getIt.registerSingleton<AttendanceDeviceService>(deviceService);
    registerAuthDependencies();
    ensureThemeDependencies(prefs: prefsHelper);
    ensureAttendanceDependencies();
    ensureHomeDependencies();
    ensureLegacyWebsiteDependencies();
    ensureRequestsDependencies();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: const Serv5HubApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(
      find.text('Enter your email or employee ID and password.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordView), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(ForgotPasswordView)))
        .clearSnackBars();

    AppRouter.router.go('/home');
    await tester.pumpAndSettle();

    expect(find.textContaining('\nServ5'), findsOneWidget);
    expect(find.text('Not checked in'), findsOneWidget);
    expect(requests, hasLength(1));
    expect(requests.single.method, 'GET');
    expect(requests.single.path, 'attendance/today');
    expect(requests.single.queryParameters, isEmpty);

    final Finder attendanceAction = find.byKey(
      const ValueKey<String>('attendance-action'),
    );
    await tester.ensureVisible(attendanceAction);
    await tester.tap(attendanceAction);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Working now'), findsOneWidget);
    expect(
      find.descendant(of: attendanceAction, matching: find.text('Check Out')),
      findsOneWidget,
    );
    expect(
      tester.widget<ElevatedButton>(attendanceAction).onPressed,
      isNotNull,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Attendance recorded successfully.'), findsOneWidget);
    expect(find.text('Late'), findsOneWidget);
    expect(find.text('Cairo Main Branch · CAI-01'), findsOneWidget);
    expect(find.text('12 minutes'), findsOneWidget);
    expect(find.text('178798.64 m'), findsOneWidget);
    expect(
      find.text(
        'Branch coordinates are missing on the server. Please ask the backend team to review the branch location settings.',
      ),
      findsOneWidget,
    );
    expect(requests, hasLength(3));
    expect(requests[1].method, 'POST');
    expect(requests[1].path, 'attendance/check-in');
    expect(requests[2].method, 'GET');
    expect(requests[2].path, 'attendance/today');
    expect(requests[2].queryParameters, isEmpty);
    expect(requests[1].headers['Authorization'], 'Bearer test-access-token');
    expect(requests[1].data, <String, dynamic>{
      'device_id': 'test-device-id',
      'latitude': 30.04442,
      'longitude': 31.235712,
      'wifi_ssid': 'Serv5_HQ_Office',
      'wifi_bssid': '00:14:22:01:23:45',
    });

    await tester.tap(attendanceAction);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(requests, hasLength(5));
    expect(requests[3].path, 'attendance/check-out');
    expect(requests[3].data, <String, dynamic>{
      'device_id': 'test-device-id',
      'latitude': 31.04442,
      'longitude': 32.235712,
      'wifi_ssid': 'Serv5_HQ_Office',
      'wifi_bssid': '00:14:22:01:23:45',
    });
    expect(requests[4].method, 'GET');
    expect(requests[4].path, 'attendance/today');
    expect(requests[4].queryParameters, isEmpty);
    expect(
      find.byKey(const ValueKey<String>('attendance-action')),
      findsNothing,
    );
    expect(find.text('Checked out'), findsOneWidget);
    expect(find.text('Attendance checked out successfully.'), findsOneWidget);

    final Finder attendanceDetailsEntry = find.byKey(
      const ValueKey<String>('attendance-details-entry'),
    );
    await tester.ensureVisible(attendanceDetailsEntry);
    await tester.tap(attendanceDetailsEntry);
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
    expect(find.text('Checked out'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey<String>('attendance-back')));
    await tester.pumpAndSettle();
    expect(find.textContaining('\nServ5'), findsOneWidget);

    AppRouter.router.go('/login');
    await tester.pumpAndSettle();
    AppRouter.router.go('/home');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('attendance-action')),
      findsNothing,
    );
    expect(find.text('Checked out'), findsOneWidget);
    expect(
      requests.where(
        (RequestOptions request) => request.path == 'attendance/today',
      ),
      hasLength(4),
    );
  });
}

class _TestTokenStorageService extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async => 'test-access-token';

  @override
  Future<bool> isAccessTokenExpired({
    Duration clockSkew = const Duration(seconds: 15),
  }) async => false;

  @override
  Future<String?> getVisitorToken() async => null;
}

class _FakeAttendanceDeviceService implements AttendanceDeviceService {
  int _requestCount = 0;

  @override
  Future<CheckInRequestModel> createRequest() async {
    _requestCount++;
    return CheckInRequestModel(
      deviceId: 'test-device-id',
      latitude: _requestCount == 1 ? 30.04442 : 31.04442,
      longitude: _requestCount == 1 ? 31.235712 : 32.235712,
      wifiSsid: 'Serv5_HQ_Office',
      wifiBssid: '00:14:22:01:23:45',
    );
  }
}

Map<String, dynamic> _attendanceResponse({
  required String message,
  required bool checkedOut,
}) => <String, dynamic>{
  'success': true,
  'message': message,
  'data': _attendanceData(checkedOut: checkedOut),
};

Map<String, dynamic> _attendanceData({required bool checkedOut}) =>
    <String, dynamic>{
      'uuid': 'c79fbe54-954a-44fe-932d-304a434c44a2',
      'date': '2026-11-15',
      'check_in_time': '2026-11-15T09:12:00+02:00',
      'check_out_time': checkedOut ? '2026-11-15T17:00:00+02:00' : null,
      'status': 'late',
      'status_label': 'Late',
      'delay_minutes': 12,
      'check_in_location': <String, dynamic>{
        'latitude': 30.04442,
        'longitude': 31.235712,
      },
      'check_out_location': checkedOut
          ? <String, dynamic>{'latitude': 30.04442, 'longitude': 31.235712}
          : null,
      'check_in_distance_meters': 178798.64,
      'check_out_distance_meters': checkedOut ? 178798.64 : null,
      'branch': <String, dynamic>{
        'name': 'Cairo Main Branch',
        'code': 'CAI-01',
        'lat': null,
        'lng': null,
        'radius_meters': 200,
      },
      'created_at': null,
      'updated_at': null,
    };
