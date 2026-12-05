import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/features/tasks/domain/entities/task_entity.dart';
import 'package:serv5_hub/features/tasks/domain/repo/tasks_repository.dart';
import 'package:serv5_hub/features/tasks/presentation/view/task_details_view.dart';
import 'package:serv5_hub/features/tasks/presentation/view/tasks_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fake_tasks_repository.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerLazySingleton<TasksRepository>(
      () => FakeTasksRepository(
        tasks: <TaskEntity>[
          TaskEntity(
            id: 'payroll-report',
            title: 'Prepare monthly payroll report',
            description: 'Review payroll before submission',
            team: 'Finance',
            dueAt: DateTime.now().add(const Duration(days: 1)),
            priority: TaskPriority.high,
            status: TaskStatus.inProgress,
            assignedBy: 'Omar',
            assignedTo: 'You',
            createdAt: DateTime.now(),
            startedAt: DateTime.now(),
            progress: 0.5,
          ),
        ],
      ),
    );
    ensureTasksDependencies();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('opens task details and completes a task', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _createRouter();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
    await _pumpTasks(tester, router);

    await tester.tap(find.text('Prepare monthly payroll report').first);
    await tester.pumpAndSettle();
    expect(find.text('Task details'), findsOneWidget);

    final Finder completeButton = find.text('Mark as complete');
    await tester.ensureVisible(completeButton);
    await tester.tap(completeButton);
    await tester.pumpAndSettle();
    expect(find.text('Reopen task'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final Finder completedFilter = find.byKey(
      const ValueKey<String>('task-filter-completed'),
    );
    await tester.ensureVisible(completedFilter);
    await tester.tap(completedFilter);
    await tester.pumpAndSettle();
    expect(find.text('Prepare monthly payroll report'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('add-task-button')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('add-task-button')));
    await tester.pumpAndSettle();
    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Prepare welcome packs');
    await tester.enterText(fields.at(1), 'Pack new employee materials');
    await tester.enterText(fields.at(2), 'People team');
    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('task-filter-pending')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('task-filter-pending')));
    await tester.pumpAndSettle();
    expect(find.text('Prepare welcome packs'), findsOneWidget);

    tester.view.physicalSize = const Size(320, 640);
    await tester.element(find.byType(TasksView)).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('مهامك'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

GoRouter _createRouter() {
  return GoRouter(
    initialLocation: '/tasks',
    routes: <RouteBase>[
      GoRoute(
        path: '/tasks',
        name: 'tasks',
        builder: (BuildContext context, GoRouterState state) =>
            const TasksView(),
        routes: <RouteBase>[
          GoRoute(
            path: ':taskId',
            name: 'taskDetails',
            builder: (BuildContext context, GoRouterState state) =>
                TaskDetailsView(taskId: state.pathParameters['taskId']!),
          ),
        ],
      ),
    ],
  );
}

Future<void> _pumpTasks(WidgetTester tester, GoRouter router) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: Builder(
        builder: (BuildContext context) => ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (BuildContext context, Widget? child) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightForLocale(context.locale),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
