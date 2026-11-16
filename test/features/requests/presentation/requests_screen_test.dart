import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' as su;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/app.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/navigation/app_routing.dart';
import 'package:serv5_hub/core/theming/app_theme.dart';
import 'package:serv5_hub/features/requests/presentation/view/requests_screen.dart';

void main() {
  testWidgets('Requests screen is localized for supported languages', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await EasyLocalization.ensureInitialized();
    AppRouter.router.go(AppRoutes.requests);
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
    await _expectLocalizedScreen(
      tester,
      locale: const Locale('fr'),
      expectedTexts: <String>[
        'Libre-service',
        'Solde de congés',
        'Mes demandes',
        'Soumise le 12 mai',
      ],
    );
  });

  testWidgets('Requests Home navigation pops and preserves the Home route', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await EasyLocalization.ensureInitialized();
    late final GoRouter router;
    router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.home,
          name: AppRoutes.homeName,
          builder: (BuildContext context, GoRouterState state) => _HomeProbe(
            onOpenRequests: () {
              router.pushNamed(AppRoutes.requestsName);
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.requests,
          name: AppRoutes.requestsName,
          builder: (BuildContext context, GoRouterState state) =>
              const RequestsScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_NavigationTestApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('increment-home')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('open-requests')));
    await tester.pumpAndSettle();
    expect(find.byType(RequestsScreen), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    _expectHomePreserved(tester, router);

    await tester.tap(find.byKey(const ValueKey<String>('open-requests')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectHomePreserved(tester, router);

    await tester.tap(find.byKey(const ValueKey<String>('open-requests')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('open-requests')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    _expectHomePreserved(tester, router);
  });
}

void _expectHomePreserved(WidgetTester tester, GoRouter router) {
  expect(find.byType(_HomeProbe), findsOneWidget);
  expect(find.text('Home counter: 1'), findsOneWidget);
  expect(router.canPop(), isFalse);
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
      supportedLocales: const <Locale>[
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
      ],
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

class _HomeProbe extends StatefulWidget {
  const _HomeProbe({required this.onOpenRequests});

  final VoidCallback onOpenRequests;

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
          ElevatedButton(
            key: const ValueKey<String>('open-requests'),
            onPressed: widget.onOpenRequests,
            child: const Text('Open Requests'),
          ),
        ],
      ),
    );
  }
}
