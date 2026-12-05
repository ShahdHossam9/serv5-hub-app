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
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:serv5_hub/features/home/presentation/view/widgets/home_bottom_navigation.dart';
import 'package:serv5_hub/features/requests/presentation/manager/requests_cubit.dart';
import 'package:serv5_hub/features/requests/presentation/view/leave_request_screen.dart';
import 'package:serv5_hub/features/requests/presentation/view/permission_request_screen.dart';
import 'package:serv5_hub/features/requests/presentation/view/requests_screen.dart';
import 'package:serv5_hub/features/requests/presentation/view/widget/requestactions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Requests screen is localized for supported languages', (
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
              const RequestsScreen(),
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });

    await tester.pumpWidget(_NavigationTestApp(router: router));
    await tester.pumpAndSettle();

    await _expectLocalizedScreen(
      tester,
      locale: const Locale('en'),
      expectedTexts: <String>[
        'Self-service',
        'Leave balance',
        'My requests',
        'Submitted 12 May',
      ],
    );
    await _expectLocalizedScreen(
      tester,
      locale: const Locale('ar'),
      expectedTexts: <String>[
        'الخدمة الذاتية',
        'رصيد الإجازات',
        'طلباتي',
        'تاريخ التقديم: ١٢ مايو',
      ],
    );
    await tester
        .element(find.byType(RequestsScreen))
        .setLocale(const Locale('en'));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'request forms hide shell navigation and validate permission fields',
    (WidgetTester tester) async {
      await _configureRequestsDependencies();
      addTearDown(getIt.reset);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await EasyLocalization.ensureInitialized();
      final GoRouter router = GoRouter(
        initialLocation: '/request-actions',
        routes: <RouteBase>[
          GoRoute(
            path: '/request-actions',
            builder: (BuildContext context, GoRouterState state) =>
                const _RequestActionShellProbe(),
          ),
        ],
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
      });

      await tester.pumpWidget(_NavigationTestApp(router: router));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('bottom-navigation-0')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('request-action-leave')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LeaveRequestScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('bottom-navigation-0')),
        findsNothing,
      );
      final Finder leaveReasonField = find.byType(TextFormField).first;
      await tester.ensureVisible(leaveReasonField);
      await tester.enterText(leaveReasonField, '   ');
      await tester.pumpAndSettle();
      expect(find.text('A reason cannot contain only spaces.'), findsOneWidget);
      await tester.enterText(leaveReasonField, '');
      await tester.pumpAndSettle();
      expect(find.text('A reason cannot contain only spaces.'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('request-action-permission')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PermissionRequestScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('bottom-navigation-0')),
        findsNothing,
      );
      final Finder durationField = find.byType(TextFormField).first;
      await tester.ensureVisible(durationField);
      await tester.enterText(durationField, 'NaN');
      final Finder submitButton = find.text('Submit request');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Duration must be greater than zero.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final Finder permissionReasonField = find.byType(TextFormField).last;
      await tester.ensureVisible(permissionReasonField);
      await tester.enterText(permissionReasonField, '   ');
      await tester.pumpAndSettle();
      expect(find.text('A reason cannot contain only spaces.'), findsOneWidget);
      await tester.enterText(permissionReasonField, '');
      await tester.pumpAndSettle();
      expect(find.text('A reason cannot contain only spaces.'), findsNothing);
      await tester.enterText(durationField, '2');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Select a requested time.'), findsOneWidget);
      final Finder requestedTimeField = find.byIcon(Icons.access_time_rounded);
      await tester.ensureVisible(requestedTimeField);
      await tester.tap(requestedTimeField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Select a requested time.'), findsNothing);
      expect(find.text('Select a date.'), findsOneWidget);
      final Finder requestedDateField = find.byIcon(
        Icons.calendar_today_rounded,
      );
      await tester.ensureVisible(requestedDateField);
      await tester.tap(requestedDateField);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Select a date.'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('bottom-navigation-0')),
        findsOneWidget,
      );
    },
  );

  testWidgets('all bottom navigation branches switch and preserve Home', (
    WidgetTester tester,
  ) async {
    await _configureRequestsDependencies();
    addTearDown(getIt.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await EasyLocalization.ensureInitialized();
    late final GoRouter router;
    router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder:
              (
                BuildContext context,
                GoRouterState state,
                StatefulNavigationShell shell,
              ) => PopScope<Object?>(
                canPop: shell.currentIndex == 0,
                onPopInvokedWithResult: (bool didPop, Object? result) {
                  if (!didPop && shell.currentIndex != 0) shell.goBranch(0);
                },
                child: Scaffold(
                  body: shell,
                  bottomNavigationBar: HomeBottomNavigation(
                    selectedIndex: shell.currentIndex,
                    colors: context.colors,
                    onSelected: (int index) => shell.goBranch(
                      index,
                      initialLocation: index == shell.currentIndex,
                    ),
                  ),
                ),
              ),
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.home,
                  name: AppRoutes.homeName,
                  builder: (BuildContext context, GoRouterState state) =>
                      const _HomeProbe(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.requests,
                  name: AppRoutes.requestsName,
                  builder: (BuildContext context, GoRouterState state) =>
                      const RequestsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.tasks,
                  name: AppRoutes.tasksName,
                  builder: (BuildContext context, GoRouterState state) =>
                      const _TasksProbe(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.profile,
                  name: AppRoutes.profileName,
                  builder: (BuildContext context, GoRouterState state) =>
                      const _ProfileProbe(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });

    await tester.pumpWidget(_NavigationTestApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('increment-home')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-1')));
    await tester.pumpAndSettle();
    expect(find.byType(RequestsScreen), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('bottom-navigation-0')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-0')));
    await tester.pumpAndSettle();
    _expectHomePreserved(tester);

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-1')));
    await tester.pumpAndSettle();
    expect(find.byType(RequestsScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-2')));
    await tester.pumpAndSettle();
    expect(find.byType(_TasksProbe), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-3')));
    await tester.pumpAndSettle();
    expect(find.byType(_ProfileProbe), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('bottom-navigation-1')));
    await tester.pumpAndSettle();
    expect(find.byType(RequestsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectHomePreserved(tester);
  });
}

void _expectHomePreserved(WidgetTester tester) {
  expect(find.byType(_HomeProbe), findsOneWidget);
  expect(find.text('Home counter: 1'), findsOneWidget);
}

Future<void> _expectLocalizedScreen(
  WidgetTester tester, {
  required Locale locale,
  required List<String> expectedTexts,
}) async {
  await tester.element(find.byType(RequestsScreen)).setLocale(locale);
  await tester.pumpAndSettle();

  for (final String text in expectedTexts) {
    expect(find.textContaining(text), findsOneWidget);
  }
  expect(
    find.textContaining(RegExp(r'(requests|navigation)\.[A-Za-z]+')),
    findsNothing,
  );
  expect(tester.takeException(), isNull);
}

class _NavigationTestApp extends StatelessWidget {
  const _NavigationTestApp({required this.router});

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

class _RequestActionShellProbe extends StatelessWidget {
  const _RequestActionShellProbe();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestsCubit>(
      create: (_) => getIt<RequestsCubit>(),
      child: Scaffold(
        body: Navigator(
          onGenerateRoute: (RouteSettings settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) =>
                const Scaffold(body: Center(child: RequestActions())),
          ),
        ),
        bottomNavigationBar: HomeBottomNavigation(
          selectedIndex: 1,
          colors: context.colors,
          onSelected: (_) {},
        ),
      ),
    );
  }
}

class _HomeProbe extends StatefulWidget {
  const _HomeProbe();

  @override
  State<_HomeProbe> createState() => _HomeProbeState();
}

class _HomeProbeState extends State<_HomeProbe> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Text('Home counter: $_counter'),
          ElevatedButton(
            key: const ValueKey<String>('increment-home'),
            onPressed: () => setState(() => _counter++),
            child: const Text('Increment'),
          ),
        ],
      ),
    );
  }
}

class _TasksProbe extends StatelessWidget {
  const _TasksProbe();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Tasks'));
}

class _ProfileProbe extends StatelessWidget {
  const _ProfileProbe();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Profile'));
}

Future<void> _configureRequestsDependencies() async {
  SharedPreferences.setMockInitialValues(<String, Object>{'locale': 'en'});
  await getIt.reset();
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final ApiService apiService = await ApiService.create(
    SharedPrefsHelper(sharedPreferences: preferences),
    tokenStorageService: _RequestsTestTokenStorage(),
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
  getIt.registerSingleton<TokenStorageService>(_RequestsTestTokenStorage());
  apiService.dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: _requestsResponse,
          ),
        );
      },
    ),
  );
  getIt.registerSingleton<ApiService>(apiService);
  ensureRequestsDependencies();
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

const Map<String, dynamic> _requestsResponse = <String, dynamic>{
  'status': true,
  'data': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 4,
      'uuid': 'leave-4',
      'title': 'Annual leave',
      'title_ar': 'إجازة سنوية',
      'title_en': 'Annual leave',
      'type_name': 'Annual leave',
      'request_type': 'leave',
      'date_range': '20 - 22 May',
      'date_range_ar': '20 - 22 مايو',
      'duration': 3,
      'duration_unit': 'days',
      'duration_label': '3 days',
      'duration_label_ar': '٣ أيام',
      'submitted_date': '12 May',
      'submitted_date_ar': '١٢ مايو',
      'submitted_date_en': '12 May',
      'status': 'pending',
      'status_label_ar': 'قيد الانتظار',
      'status_label_en': 'Pending',
      'reason': 'Family emergency',
    },
  ],
  'meta': <String, dynamic>{
    'balance_card': <String, dynamic>{
      'leave_type_id': 1,
      'leave_type_name': 'Annual leave',
      'available_days': 14,
      'used_days': 6,
      'total_allowance': 20,
      'progress': 0.3,
    },
    'balances': <Map<String, dynamic>>[
      <String, dynamic>{
        'leave_type_id': 1,
        'leave_type_name': 'Annual leave',
        'available_days': 14,
        'used_days': 6,
        'total_allowance': 20,
      },
    ],
    'filter_options': <String, dynamic>{
      'statuses': <Map<String, dynamic>>[
        <String, dynamic>{'key': 'all', 'label': 'All', 'label_ar': 'الكل'},
        <String, dynamic>{
          'key': 'pending',
          'label': 'Pending',
          'label_ar': 'قيد الانتظار',
        },
      ],
      'request_types': <Map<String, dynamic>>[
        <String, dynamic>{'key': 'all', 'label': 'All', 'label_ar': 'الكل'},
        <String, dynamic>{
          'key': 'leave',
          'label': 'Leave',
          'label_ar': 'إجازة',
        },
      ],
      'leave_types': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'name': 'Annual leave',
          'name_ar': 'إجازة سنوية',
          'name_en': 'Annual leave',
          'type': 'daily',
          'is_hourly': false,
        },
      ],
    },
    'pagination': <String, dynamic>{
      'current_page': 1,
      'last_page': 1,
      'per_page': 15,
      'total': 1,
    },
  },
};
