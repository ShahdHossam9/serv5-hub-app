import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/app.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/features/auth/presentation/view/forgot_password_view.dart';
import 'package:serv5_hub/features/auth/presentation/view/login_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Serv5 Hub starts on the login screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    registerAuthDependencies();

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
  });
}
