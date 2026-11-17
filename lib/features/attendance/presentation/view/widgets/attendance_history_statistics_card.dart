import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../domain/entities/attendance_history_entity.dart';

class AttendanceHistoryStatisticsCard extends StatelessWidget {
  const AttendanceHistoryStatisticsCard({required this.statistics, super.key});

  final AttendanceHistoryStatisticsEntity statistics;

  @override
  Widget build(BuildContext context) {
    final List<_Statistic> statisticsList = <_Statistic>[
      _Statistic('attendance.stats.totalDays', statistics.totalDays),
      _Statistic('attendance.stats.presentDays', statistics.presentDays),
      _Statistic('attendance.stats.lateDays', statistics.lateDays),
      _Statistic('attendance.stats.absentDays', statistics.absentDays),
      _Statistic('attendance.stats.permissionDays', statistics.permissionDays),
      _Statistic('attendance.stats.leaveDays', statistics.leaveDays),
      _Statistic('attendance.stats.weekendDays', statistics.weekendDays),
      _Statistic(
        'attendance.stats.totalDelayMinutes',
        statistics.totalDelayMinutes,
      ),
      _Statistic(
        'attendance.stats.totalWorkMinutes',
        statistics.totalWorkMinutes,
      ),
      _Statistic('attendance.stats.totalWorkHours', statistics.totalWorkHours),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border, width: 1.2),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double tileWidth = (constraints.maxWidth - 10.w) / 2;
          return Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: statisticsList
                .map(
                  (_Statistic statistic) => SizedBox(
                    width: tileWidth,
                    child: _StatisticTile(statistic: statistic),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _Statistic {
  const _Statistic(this.labelKey, this.value);

  final String labelKey;
  final num? value;
}

class _StatisticTile extends StatelessWidget {
  const _StatisticTile({required this.statistic});

  final _Statistic statistic;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>(statistic.labelKey),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            statistic.labelKey.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FontStyles.sansRegular(context, fontSize: 9.5.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            statistic.value?.toString() ?? '—',
            style: FontStyles.sansBold(
              context,
              fontSize: 14.sp,
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
