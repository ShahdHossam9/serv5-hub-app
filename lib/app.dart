import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' as su;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'core/navigation/app_routing.dart';
import 'core/theming/app_theme.dart';

/// Root application widget that configures theme, localization,
/// responsive sizing, and named-route navigation.
class Serv5HubApp extends StatelessWidget {
  const Serv5HubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) => su.ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? child) => MaterialApp.router(
          title: 'appTitle'.trExists() ? 'appTitle'.tr() : 'Serv5 Hub',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightForLocale(context.locale),
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}

typedef App = Serv5HubApp;
