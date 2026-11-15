import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/app.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/navigation/app_routing.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('attendance details switches tabs and expands history records', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    ensureHomeDependencies();
    AppRouter.router.go(AppRoutes.attendanceDetails);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const <Locale>[
          Locale('ar'),
          Locale('en'),
          Locale('fr'),
        ],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: const Serv5HubApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today’s attendance'), findsOneWidget);
    expect(find.text('No attendance activity yet.'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('attendance-tab-History')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Past attendance'), findsOneWidget);

    final Finder firstRecord = find.byKey(
      const ValueKey<String>('history-attendance.historyDate1'),
    );
    await tester.ensureVisible(firstRecord);
    await tester.tap(firstRecord);
    await tester.pumpAndSettle();
    expect(find.text('Checked in · 8:54 AM'), findsOneWidget);
    expect(find.text('Checked out · 5:02 PM'), findsOneWidget);
  });
}
