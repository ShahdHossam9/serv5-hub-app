import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/di/service_locator.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

import 'widgets/auth_brand.dart';
import 'widgets/auth_progress_indicator.dart';

class SessionCheckView extends StatefulWidget {
  const SessionCheckView({super.key});

  @override
  State<SessionCheckView> createState() => _SessionCheckViewState();
}

class _SessionCheckViewState extends State<SessionCheckView> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    if (!getIt.isRegistered<AuthSessionManager>()) {
      await Future<void>.delayed(Duration.zero);
      if (mounted) context.go(AppRoutes.login);
      return;
    }
    final AuthSessionManager manager = getIt<AuthSessionManager>();
    final bool authenticated = await manager.ensureInitialized();
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    context.go(
      authenticated ? AppRoutes.home : AppRoutes.login,
      extra: authenticated
          ? null
          : <String, bool>{'sessionExpired': manager.sessionExpired},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SizedBox.expand(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const AuthBrand(),
                SizedBox(height: 27.h),
                const AuthProgressIndicator(),
                SizedBox(height: 25.h),
                Text(
                  'Checking your session',
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 18.sp,
                    color: context.colors.onBackground,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  'We’re securely preparing your workspace.',
                  textAlign: TextAlign.center,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 13.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
                SizedBox(height: 32.h),
                Text(
                  'Your session is protected.',
                  textAlign: TextAlign.center,
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 11.sp,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
