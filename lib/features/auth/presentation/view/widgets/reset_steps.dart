import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:serv5_hub/core/theming/app_colors_extension.dart';
import 'package:serv5_hub/core/theming/font_styles.dart';

class ResetSteps extends StatelessWidget {
  const ResetSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _Step(number: '1', label: 'login.verifyStep'.tr(), active: true),
        Expanded(child: Divider(color: context.colors.border, thickness: 1)),
        _Step(number: '2', label: 'login.newPasswordStep'.tr(), active: true),
        Expanded(child: Divider(color: context.colors.border, thickness: 1)),
        _Step(number: '3', label: 'login.doneStep'.tr(), active: false),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.label,
    required this.active,
  });

  final String number;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70.w,
      child: Column(
        children: <Widget>[
          Container(
            width: 21.w,
            height: 21.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? context.colors.primary
                  : context.colors.mutedSurface,
              borderRadius: BorderRadius.circular(7.r),
            ),
            child: Text(
              number,
              style: FontStyles.sansRegular(
                context,
                fontSize: 12.sp,
                color: active
                    ? context.colors.onPrimary
                    : context.colors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: FontStyles.sansBold(
              context,
              fontSize: 10.sp,
              color: active
                  ? context.colors.primary
                  : context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
