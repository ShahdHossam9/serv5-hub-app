import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../domain/entities/attendance_history_entity.dart';

class AttendanceHistoryStatisticsCard extends StatelessWidget {
  const AttendanceHistoryStatisticsCard({required this.summary, super.key});

  final AttendanceHistorySummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    final List<_Statistic> statisticsList = <_Statistic>[
      _Statistic('attendance.stats.totalDays', summary.totalDays),
      _Statistic('attendance.stats.presentDays', summary.presentDays),
      _Statistic('attendance.stats.lateDays', summary.lateDays),
      _Statistic('attendance.stats.absentDays', summary.absentDays),
      _Statistic('attendance.stats.permissionDays', summary.permissionDays),
      _Statistic('attendance.stats.leaveDays', summary.leaveDays),
      _Statistic('attendance.stats.weekendDays', summary.weekendDays),
      _Statistic('attendance.stats.totalWorkHours', summary.totalWorkHours),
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
