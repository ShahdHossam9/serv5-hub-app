import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/app.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/navigation/app_routing.dart';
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
    await EasyLocalization.ensureInitialized();
    registerAuthDependencies();
    ensureHomeDependencies();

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

    AppRouter.router.go('/home');
    await tester.pumpAndSettle();

    expect(find.text('Good morning,\nOmar'), findsOneWidget);
    expect(find.text('Not checked in'), findsOneWidget);

    final Finder attendanceAction = find.byKey(
      const ValueKey<String>('attendance-action'),
    );
    await tester.ensureVisible(attendanceAction);
    await tester.tap(attendanceAction);
    await tester.pump();

    expect(find.text('Working now'), findsOneWidget);
    expect(
      find.descendant(of: attendanceAction, matching: find.text('Check Out')),
      findsOneWidget,
    );

    await tester.tap(attendanceAction);
    await tester.pump();
    expect(find.text('Not checked in'), findsOneWidget);

    final Finder attendanceDetailsEntry = find.byKey(
      const ValueKey<String>('attendance-details-entry'),
    );
    await tester.ensureVisible(attendanceDetailsEntry);
    await tester.tap(attendanceDetailsEntry);
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
    expect(find.text('Checked out'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('attendance-back')));
    await tester.pumpAndSettle();
    expect(find.text('Good morning,\nOmar'), findsOneWidget);
  });
}
