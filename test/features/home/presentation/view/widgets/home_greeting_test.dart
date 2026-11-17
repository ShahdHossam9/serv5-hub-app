import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/features/home/presentation/manager/home_state.dart';
import 'package:serv5_hub/features/home/presentation/view/widgets/home_greeting.dart';
import 'package:serv5_hub/features/home/presentation/view/widgets/home_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildHeader({
  required String? userName,
  required HomeGreetingPeriod period,
  required Locale locale,
}) => EasyLocalization(
  supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
  path: 'assets/translations',
  fallbackLocale: const Locale('en'),
  startLocale: locale,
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
          body: HomeHeader(userName: userName, greetingPeriod: period),
        ),
      ),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{'locale': 'en'});
    await EasyLocalization.ensureInitialized();
  });

  group('greetingFirstName', () {
    test('uses the first token and trims whitespace', () {
      expect(greetingFirstName('  Ali   Abdullah  '), 'Ali');
    });

    test('falls back for null, empty, and whitespace names', () {
      expect(greetingFirstName(null), 'Serv5');
      expect(greetingFirstName(''), 'Serv5');
      expect(greetingFirstName('   \t\n '), 'Serv5');
    });
  });

  group('greetingPeriodFor', () {
    test('selects morning, afternoon, and evening periods', () {
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 4, 59)),
        HomeGreetingPeriod.evening,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 5)),
        HomeGreetingPeriod.morning,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 11, 59)),
        HomeGreetingPeriod.morning,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 12)),
        HomeGreetingPeriod.afternoon,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 17, 59)),
        HomeGreetingPeriod.afternoon,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 11, 17, 18)),
        HomeGreetingPeriod.evening,
      );
    });
  });

  testWidgets('renders the first name and fallback in localized greetings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _buildHeader(
        userName: '  Ali   Abdullah  ',
        period: HomeGreetingPeriod.morning,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good morning,\nAli'), findsOneWidget);
    expect(find.text('Good morning,\nAli Mohamed'), findsNothing);

    await tester.pumpWidget(
      _buildHeader(
        userName: null,
        period: HomeGreetingPeriod.afternoon,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,\nServ5'), findsOneWidget);

    await tester.pumpWidget(
      _buildHeader(
        userName: '   ',
        period: HomeGreetingPeriod.evening,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good evening,\nServ5'), findsOneWidget);
  });

  testWidgets('uses the Arabic morning greeting with the first name', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'locale': 'ar'});
    await EasyLocalization.ensureInitialized();

    await tester.pumpWidget(
      _buildHeader(
        userName: 'Ali Mohamed',
        period: HomeGreetingPeriod.morning,
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(find.text('صباح الخير،\nAli'), findsOneWidget);
  });
}
