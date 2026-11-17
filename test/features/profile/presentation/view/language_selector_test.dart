import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/features/profile/presentation/view/settings_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp() => EasyLocalization(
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
        home: const SettingsView(),
      ),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.locale: 'en',
    });
    await EasyLocalization.ensureInitialized();
  });

  void setTestViewSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('language selector opens, applies, and persists the locale', (
    WidgetTester tester,
  ) async {
    setTestViewSize(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Language'));
    await tester.pumpAndSettle();

    expect(find.text('Arabic'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(StorageKeys.locale), 'ar');
    expect(find.text('اللغة'), findsWidgets);
    expect(find.text('الإعدادات'), findsOneWidget);

    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.locale: 'ar',
    });
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('اللغة'), findsWidgets);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
