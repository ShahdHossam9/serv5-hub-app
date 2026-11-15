import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import 'attendance_formatters.dart';
import 'home_section_heading.dart';

class AttendanceDetailsSection extends StatelessWidget {
  const AttendanceDetailsSection({
    required this.isCheckedIn,
    required this.checkInTime,
    required this.checkOutTime,
    required this.onTap,
    super.key,
  });

  final bool isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;
    final bool hasAttendance = checkInTime != null;
    final List<(String, String)> rows = hasAttendance
        ? <(String, String)>[
            ('home.schedule'.tr(), 'home.flexibleHours'.tr()),
            ('home.actualCheckIn'.tr(), formatAttendanceTime(checkInTime!)),
            (
              'home.actualCheckOut'.tr(),
              checkOutTime == null
                  ? 'home.afterCheckOut'.tr()
                  : formatAttendanceTime(checkOutTime!),
            ),
          ]
        : <(String, String)>[
            ('home.schedule'.tr(), 'home.flexibleHours'.tr()),
            ('home.attendanceRecord'.tr(), 'home.notStarted'.tr()),
            ('home.details'.tr(), 'home.availableAfterCheckIn'.tr()),
          ];

    return Semantics(
      button: true,
      label: 'attendance.openDetails'.tr(),
      child: InkWell(
        key: const ValueKey<String>('attendance-details-entry'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HomeSectionHeading(
              title: 'home.attendanceDetails'.tr(),
              trailing: 'home.today'.tr(),
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.border, width: 1.2),
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Column(
                children: <Widget>[
                  for (int index = 0; index < rows.length; index++) ...<Widget>[
                    _DetailRow(label: rows[index].$1, value: rows[index].$2),
                    if (index < rows.length - 1)
                      Divider(height: 1.h, color: colors.border),
                  ],
                  if (hasAttendance) ...<Widget>[
                    Divider(height: 1.h, color: colors.border),
                    _DetailRow(
                      label: 'home.attendanceStatus'.tr(),
                      value:
                          (isCheckedIn
                                  ? 'attendance.inProgress'
                                  : 'attendance.present')
                              .tr(),
                      badge: true,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.badge = false,
  });

  final String label;
  final String value;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: FontStyles.sansRegular(
                context,
                fontSize: 12.sp,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (badge)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: colors.aiTint,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                value,
                style: FontStyles.sansSemiBold(
                  context,
                  fontSize: 11.sp,
                  color: colors.aiAccent,
                ),
              ),
            )
          else
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: FontStyles.sansBold(
                  context,
                  fontSize: 12.sp,
                  color: value == 'home.notStarted'.tr()
                      ? colors.textSecondary
                      : colors.brandNavy,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
