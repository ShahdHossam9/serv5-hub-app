import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class AuthBackBar extends StatelessWidget {
  const AuthBackBar({required this.title, this.action, super.key});

  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        TextButton.icon(
          onPressed: () => context.go(AppRoutes.login),
          icon: IconTheme(
            data: IconThemeData(size: 22.r),
            child: const BackButtonIcon(),
          ),
          label: Text(title),
          style: TextButton.styleFrom(
            foregroundColor: context.colors.primary,
            padding: EdgeInsets.zero,
            textStyle: FontStyles.sansBold(
              context,
              fontSize: 12.sp,
              color: context.colors.primary,
            ),
          ),
        ),
        const Spacer(),
        if (action != null)
          Text(
            action!,
            style: FontStyles.sansBold(
              context,
              fontSize: 12.sp,
              color: context.colors.textSecondary,
            ),
          ),
      ],
    );
  }
}
