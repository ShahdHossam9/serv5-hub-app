import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_overview_entity.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/attendance_overview_state.dart';
import 'package:serv5_hub/features/attendance/presentation/view/widgets/attendance_employee_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('searches by employee identity and selects all employees', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(<String, Object>{'locale': 'en'});
    await EasyLocalization.ensureInitialized();
    final List<AttendanceOverviewEmployeeEntity> employees =
        <AttendanceOverviewEmployeeEntity>[
          _employee(2, 'Maryam Tarek', 'EMP-0002'),
          _employee(3, 'Sara Adel', 'EMP-0003'),
        ];
    final AttendanceOverviewState state = AttendanceOverviewState(
      fromDate: '2026-12-01',
      toDate: '2026-12-09',
      employees: employees,
      areEmployeesComplete: true,
    );
    final StreamController<AttendanceOverviewState> stateUpdates =
        StreamController<AttendanceOverviewState>.broadcast();
    addTearDown(stateUpdates.close);
    AttendanceOverviewEmployeeEntity? selected;
    bool wasSelected = false;

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: Builder(
          builder: (BuildContext context) => ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (BuildContext context, Widget? child) => MaterialApp(
              theme: AppTheme.lightForLocale(context.locale),
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Scaffold(
                body: Center(
                  child: AttendanceEmployeePicker(
                    state: state,
                    stateStream: stateUpdates.stream,
                    onSelected: (AttendanceOverviewEmployeeEntity? employee) {
                      wasSelected = true;
                      selected = employee;
                    },
                    onRetry: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('attendance-overview-employee-picker')),
    );
    await tester.pumpAndSettle();
    stateUpdates.add(
      state.copyWith(
        clearEmployees: true,
        isLoadingEmployees: true,
        areEmployeesComplete: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(
      find.text('Loading employees from all attendance pages…'),
      findsOneWidget,
    );
    stateUpdates.add(state);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('attendance-overview-employee-search')),
      'maryam',
    );
    await tester.pumpAndSettle();

    expect(find.text('Maryam Tarek'), findsOneWidget);
    expect(find.text('EMP-0002'), findsOneWidget);
    expect(find.text('Sara Adel'), findsNothing);

    await tester.tap(find.text('Maryam Tarek'));
    await tester.pumpAndSettle();
    expect(wasSelected, isTrue);
    expect(selected?.id, 2);

    await tester.tap(
      find.byKey(const ValueKey<String>('attendance-overview-employee-picker')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('attendance-overview-all-employees')),
    );
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });
}

AttendanceOverviewEmployeeEntity _employee(
  int id,
  String name,
  String employeeCode,
) => AttendanceOverviewEmployeeEntity(
  id: id,
  uuid: null,
  name: name,
  email: null,
  employeeCode: employeeCode,
  role: null,
  branchName: null,
);
