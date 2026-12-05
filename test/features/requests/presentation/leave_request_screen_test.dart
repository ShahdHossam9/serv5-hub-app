import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' as su;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/requests/presentation/manager/requests_cubit.dart';
import 'package:serv5_hub/features/requests/presentation/view/leave_request_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('leave date pickers stay within bounds after date changes', (
    WidgetTester tester,
  ) async {
    await _configureRequestsDependencies();
    addTearDown(getIt.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await EasyLocalization.ensureInitialized();
    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.requests,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.requests,
          builder: (BuildContext context, GoRouterState state) =>
              BlocProvider<RequestsCubit>(
                create: (_) => getIt<RequestsCubit>(),
                child: const LeaveRequestScreen(),
              ),
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });

    await tester.pumpWidget(_PickerTestApp(router: router));
    await tester.pumpAndSettle();

    final Finder submitButton = find.text('Submit request');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    expect(find.text('Select a date.'), findsNWidgets(2));

    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime startDate = today.add(const Duration(days: 1));
    final Finder startDateIcon = find
        .byIcon(Icons.calendar_today_rounded)
        .first;
    await tester.ensureVisible(startDateIcon);
    await tester.tap(startDateIcon);
    await tester.pumpAndSettle();
    await _selectDateInPicker(tester, startDate, initialDate: today);
    expect(find.text(_dateString(startDate)), findsOneWidget);
    expect(find.text('Select a date.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final DateTime endDate = startDate.add(const Duration(days: 1));
    final Finder endDateIcon = find.byIcon(Icons.calendar_today_rounded).last;
    await tester.ensureVisible(endDateIcon);
    await tester.tap(endDateIcon);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _selectDateInPicker(tester, endDate, initialDate: startDate);
    expect(find.text(_dateString(endDate)), findsOneWidget);
    expect(find.text('Select a date.'), findsNothing);

    final DateTime laterStartDate = endDate.add(const Duration(days: 1));
    await tester.ensureVisible(startDateIcon);
    await tester.tap(startDateIcon);
    await tester.pumpAndSettle();
    await _selectDateInPicker(tester, laterStartDate, initialDate: startDate);
    expect(find.text(_dateString(endDate)), findsNothing);
    expect(find.text('Select a date.'), findsOneWidget);

    await tester.ensureVisible(endDateIcon);
    await tester.tap(endDateIcon);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _selectDateInPicker(
      tester,
      laterStartDate.add(const Duration(days: 1)),
      initialDate: laterStartDate,
    );
    expect(find.text('Select a date.'), findsNothing);
  });
}

Future<void> _selectDateInPicker(
  WidgetTester tester,
  DateTime date, {
  required DateTime initialDate,
}) async {
  if (date.year != initialDate.year || date.month != initialDate.month) {
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('${date.day}').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

String _dateString(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

Future<void> _configureRequestsDependencies() async {
  SharedPreferences.setMockInitialValues(<String, Object>{'locale': 'en'});
  await getIt.reset();
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final _RequestsTestTokenStorage tokenStorage = _RequestsTestTokenStorage();
  final ApiService apiService = await ApiService.create(
    SharedPrefsHelper(sharedPreferences: preferences),
    tokenStorageService: tokenStorage,
    customDio: Dio(BaseOptions(baseUrl: ApisEndpoints.baseUrl)),
    enableLogger: false,
  );
  getIt.registerSingleton<TokenStorageService>(tokenStorage);
  getIt.registerSingleton<ApiService>(apiService);
  ensureRequestsDependencies();
}

class _PickerTestApp extends StatelessWidget {
  const _PickerTestApp({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: Builder(
        builder: (BuildContext context) {
          return ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (BuildContext context, Widget? child) => su.ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (BuildContext context, Widget? child) =>
                  MaterialApp.router(
                    locale: context.locale,
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: context.localizationDelegates,
                    theme: AppTheme.lightForLocale(context.locale),
                    routerConfig: router,
                  ),
            ),
          );
        },
      ),
    );
  }
}

class _RequestsTestTokenStorage extends TokenStorageService {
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
