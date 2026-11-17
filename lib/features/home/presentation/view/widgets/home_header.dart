import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'home.date'.tr(),
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 12.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'home.greeting'.tr(),
                style: FontStyles.sansBold(
                  context,
                  fontSize: 25.sp,
                  color: colors.brandNavy,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 56.r,
          height: 56.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.brandNavy,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            'OA',
            style: FontStyles.sansBold(
              context,
              fontSize: 17.sp,
              color: colors.surface,
            ),
          ),
        ),
      ],
    );
  }
}
