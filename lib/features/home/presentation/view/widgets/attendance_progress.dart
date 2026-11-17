import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';

class AttendanceProgress extends StatelessWidget {
  const AttendanceProgress({required this.isCheckedIn, super.key});

  final bool isCheckedIn;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Row(
      children: <Widget>[
        _ProgressStep(
          number: isCheckedIn ? '✓' : '1',
          label: 'home.checkIn'.tr(),
          isComplete: isCheckedIn,
          isCurrent: !isCheckedIn,
        ),
        _progressDivider(colors),
        _ProgressStep(
          number: '2',
          label: 'home.work'.tr(),
          isComplete: false,
          isCurrent: isCheckedIn,
        ),
        _progressDivider(colors),
        _ProgressStep(
          number: '3',
          label: 'home.checkOut'.tr(),
          isComplete: false,
          isCurrent: false,
        ),
      ],
    );
  }

  Widget _progressDivider(AppColorsExtension colors) => Expanded(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Container(height: 1.5.h, color: colors.border),
    ),
  );
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.number,
    required this.label,
    required this.isComplete,
    required this.isCurrent,
  });

  final String number;
  final String label;
  final bool isComplete;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final Color foreground = isCurrent
        ? colors.primary
        : isComplete
        ? colors.success
        : colors.textSecondary;
    final Color background = isCurrent
        ? colors.primary
        : isComplete
        ? colors.successTint
        : colors.border;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 30.r,
          height: 30.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            number,
            style: FontStyles.sansBold(
              context,
              fontSize: 12.sp,
              color: isCurrent ? colors.surface : foreground,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: FontStyles.sansSemiBold(
            context,
            fontSize: 11.sp,
            color: foreground,
          ),
        ),
      ],
    );
  }
}
