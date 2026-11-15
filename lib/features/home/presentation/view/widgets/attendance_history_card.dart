import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import 'attendance_details_components.dart';
import 'attendance_formatters.dart';

class AttendanceHistoryRecord {
  const AttendanceHistoryRecord({
    required this.dateKey,
    required this.checkIn,
    required this.checkOut,
    required this.duration,
  });

  final String dateKey;
  final TimeOfDay checkIn;
  final TimeOfDay checkOut;
  final Duration duration;
}

class AttendanceHistoryCard extends StatelessWidget {
  const AttendanceHistoryCard({
    required this.record,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final AttendanceHistoryRecord record;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorsExtension colors = context.colors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        key: ValueKey<String>('history-${record.dateKey}'),
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            border: Border.all(
              color: expanded ? colors.primary : colors.border,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      record.dateKey.tr(),
                      style: FontStyles.sansBold(
                        context,
                        fontSize: 14.sp,
                        color: colors.brandNavy,
                      ),
                    ),
                  ),
                  AttendanceStatusBadge(
                    label: formatAttendanceDuration(record.duration),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                '${formatAttendanceTimeOfDay(record.checkIn)}  ·  '
                '${formatAttendanceTimeOfDay(record.checkOut)}',
                style: FontStyles.sansRegular(
                  context,
                  fontSize: 12.sp,
                  color: colors.textSecondary,
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                child: expanded
                    ? Padding(
                        padding: EdgeInsets.only(top: 10.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Divider(height: 1.h, color: colors.border),
                            SizedBox(height: 8.h),
                            Text(
                              '${'attendance.checkedIn'.tr()} · '
                              '${formatAttendanceTimeOfDay(record.checkIn)}',
                              style: FontStyles.sansRegular(
                                context,
                                fontSize: 12.sp,
                                color: colors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${'attendance.checkedOut'.tr()} · '
                              '${formatAttendanceTimeOfDay(record.checkOut)}',
                              style: FontStyles.sansRegular(
                                context,
                                fontSize: 12.sp,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
