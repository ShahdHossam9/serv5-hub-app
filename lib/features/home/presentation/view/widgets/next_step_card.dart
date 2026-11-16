import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class NextStepCard extends StatelessWidget {
  const NextStepCard({
    required this.isCheckedIn,
    required this.isCheckedOut,
    super.key,
  });

  final bool isCheckedIn;
  final bool isCheckedOut;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: colors.aiTint,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: colors.primary,
              size: 19.r,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'home.nextStep'.tr(),
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 14.sp,
                    color: colors.brandNavy,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  (isCheckedIn
                          ? 'home.nextStepCheckedIn'
                          : isCheckedOut
                          ? 'home.nextStepCheckedOut'
                          : 'home.nextStepNotCheckedIn')
                      .tr(),
                  style: FontStyles.sansRegular(
                    context,
                    fontSize: 12.sp,
                    color: colors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
