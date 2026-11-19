import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../domain/entities/attendance_history_entity.dart';
import 'attendance_formatters.dart';

class AttendanceHistoryDayCard extends StatelessWidget {
  const AttendanceHistoryDayCard({
    required this.day,
    required this.index,
    super.key,
  });

  final AttendanceHistoryDayEntity day;
  final int index;

  @override
  Widget build(BuildContext context) {
    final Color? statusColor = _serverColor(day.statusColor);
    final Color? statusBackground = _serverColor(day.statusBg);
    final String fallbackStatusColor = _fallbackStatus(context, day.status);
    final String translatedStatus = _statusLabel(context, day.status);
    final String label = translatedStatus == '—'
        ? (day.statusLabel ?? '—')
        : translatedStatus;
    final String dateLabel = localizedAttendanceValue(
      context,
      day.dayDateLabel,
      day.dayName,
      null,
      day.date ?? '—',
    );

    return Container(
      key: ValueKey<String>('attendance-history-day-$index'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  dateLabel,
                  style: FontStyles.sansBold(
                    context,
                    fontSize: 13.sp,
                    color: context.colors.textPrimary,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  day.timeRange ?? '—',
                  style: FontStyles.sansRegular(context, fontSize: 12.sp),
                ),
                if (day.durationLabel != null &&
                    day.durationLabel!.isNotEmpty) ...<Widget>[
                  SizedBox(height: 3.h),
                  Text(
                    day.durationLabel!,
                    style: FontStyles.sansRegular(
                      context,
                      fontSize: 11.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: statusBackground ?? context.colors.surface,
              borderRadius: BorderRadius.circular(14.r),
              border: statusBackground == null
                  ? Border.all(color: context.colors.border)
                  : null,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: FontStyles.sansBold(
                context,
                fontSize: 10.sp,
                color: statusColor ?? _serverColor(fallbackStatusColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(BuildContext context, String? status) {
    switch (status) {
      case 'present':
        return 'attendance.present'.tr();
      case 'late':
        return 'attendance.late'.tr();
      case 'absent':
        return 'attendance.absent'.tr();
      case 'permission':
        return 'attendance.permission'.tr();
      case 'leave':
        return 'attendance.leave'.tr();
      case 'weekend':
        return 'attendance.weekend'.tr();
      default:
        return day.isOff ? 'attendance.weekend'.tr() : '—';
    }
  }

  String _fallbackStatus(BuildContext context, String? status) {
    switch (status) {
      case 'absent':
        return '#F44336';
      case 'late':
        return '#F59E0B';
      case 'permission':
      case 'leave':
      case 'weekend':
        return '#FF9800';
      default:
        return '#1B7F5A';
    }
  }

  Color? _serverColor(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final String hex = value.trim().replaceFirst('#', '');
    try {
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
