import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../../../core/widgets/dropdowns/app_dropdown_menu.dart';
import '../../../../../core/widgets/feedback/custom_empty_widget.dart';
import '../../../../../core/widgets/loading/custom_circle_progress_indicator.dart';
import '../../../domain/entities/attendance_history_entity.dart';
import '../../manager/attendance_details_state.dart';

class AttendanceHistoryContent extends StatelessWidget {
  const AttendanceHistoryContent({
    required this.state,
    required this.onRetry,
    required this.onMonthChanged,
    required this.onStatusChanged,
    required this.onDateChanged,
    required this.onRangeChanged,
    required this.onClearFilters,
    super.key,
  });

  final AttendanceDetailsState state;
  final VoidCallback onRetry;
  final ValueChanged<String?> onMonthChanged;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onDateChanged;
  final void Function(String? from, String? to) onRangeChanged;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final AttendanceHistoryPageEntity? page = state.historyPage;

    if (state.isHistoryLoading && page == null) {
      return SizedBox(
        height: 220.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const CustomCircleProgressIndicator(),
            SizedBox(height: 14.h),
            Text(
              'attendance.loadingHistory'.tr(),
              style: FontStyles.sansRegular(context, fontSize: 12.sp),
            ),
          ],
        ),
      );
    }

    if (page == null) {
      return SizedBox(
        height: 340.h,
        child: CustomEmptyWidget(
          title: state.historyErrorMessage ?? 'attendance.noHistory'.tr(),
          onRetry: onRetry,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AttendanceHistoryFilterBar(
          page: page,
          state: state,
          onMonthChanged: onMonthChanged,
          onStatusChanged: onStatusChanged,
          onDateChanged: onDateChanged,
          onRangeChanged: onRangeChanged,
          onClearFilters: onClearFilters,
        ),
        SizedBox(height: 14.h),
        AttendanceHistoryStatisticsCard(statistics: page.statistics),
        SizedBox(height: 14.h),
        if (state.isHistoryLoading) ...<Widget>[
          SizedBox(height: 56.h, child: const CustomCircleProgressIndicator()),
          SizedBox(height: 10.h),
        ],
        if (state.historyErrorMessage != null) ...<Widget>[
          _HistoryErrorBanner(
            message: state.historyErrorMessage!,
            onRetry: onRetry,
          ),
          SizedBox(height: 10.h),
        ],
        if (page.previousDays.isEmpty)
          SizedBox(
            height: 250.h,
            child: CustomEmptyWidget(title: 'attendance.noHistory'.tr()),
          )
        else
          ...page.previousDays.asMap().entries.map(
            (MapEntry<int, AttendanceHistoryDayEntity> entry) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: AttendanceHistoryDayCard(
                day: entry.value,
                index: entry.key,
              ),
            ),
          ),
      ],
    );
  }
}

class AttendanceHistoryFilterBar extends StatelessWidget {
  const AttendanceHistoryFilterBar({
    required this.page,
    required this.state,
    required this.onMonthChanged,
    required this.onStatusChanged,
    required this.onDateChanged,
    required this.onRangeChanged,
    required this.onClearFilters,
    super.key,
  });

  final AttendanceHistoryPageEntity page;
  final AttendanceDetailsState state;
  final ValueChanged<String?> onMonthChanged;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onDateChanged;
  final void Function(String? from, String? to) onRangeChanged;
  final VoidCallback onClearFilters;

  static const List<String> _statuses = <String>[
    'all',
    'present',
    'absent',
    'permission',
    'leave',
    'weekend',
  ];

  @override
  Widget build(BuildContext context) {
    final List<AppDropdownItem<String>> monthItems = <AppDropdownItem<String>>[
      const AppDropdownItem<String>(value: 'all', label: 'All'),
      ...page.availableMonths.map(
        (AttendanceHistoryMonthEntity month) => AppDropdownItem<String>(
          value: month.key,
          label: _localized(
            context,
            month.label,
            month.labelAr,
            month.labelEn,
            month.key,
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: KeyedSubtree(
                key: const ValueKey<String>('attendance-history-month'),
                child: AppDropdownMenu<String>(
                  value: state.selectedHistoryMonth ?? 'all',
                  items: monthItems,
                  onChanged: (String? value) =>
                      onMonthChanged(value == 'all' ? null : value),
                  hintLabel: 'attendance.all'.tr(),
                  compact: true,
                  active: state.selectedHistoryMonth != null,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _FilterButton(
                keyValue: 'attendance-history-date',
                label: state.selectedHistoryDate ?? 'attendance.date'.tr(),
                active: state.selectedHistoryDate != null,
                icon: Icons.calendar_today_outlined,
                onPressed: () => _pickDate(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: <Widget>[
            Expanded(
              child: _FilterButton(
                keyValue: 'attendance-history-range',
                label:
                    state.historyFromDate != null && state.historyToDate != null
                    ? '${state.historyFromDate} → ${state.historyToDate}'
                    : 'attendance.dateRange'.tr(),
                active:
                    state.historyFromDate != null ||
                    state.historyToDate != null,
                icon: Icons.date_range_outlined,
                onPressed: () => _pickRange(context),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _FilterButton(
                keyValue: 'attendance-history-clear',
                label: 'attendance.clearFilters'.tr(),
                active: false,
                icon: Icons.filter_alt_off_outlined,
                onPressed: onClearFilters,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _statuses
                .map(
                  (String status) => Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: _StatusChip(
                      status: status,
                      label: _statusLabel(context, status),
                      selected: state.selectedHistoryStatus == status,
                      onSelected: () => onStatusChanged(status),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      locale: context.locale,
      initialDate: DateTime.tryParse(state.selectedHistoryDate ?? '') ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (!context.mounted || picked == null) return;
    onDateChanged(_formatDate(picked));
  }

  Future<void> _pickRange(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? from = await showDatePicker(
      context: context,
      locale: context.locale,
      initialDate: DateTime.tryParse(state.historyFromDate ?? '') ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (!context.mounted || from == null) return;
    final DateTime? to = await showDatePicker(
      context: context,
      locale: context.locale,
      initialDate: DateTime.tryParse(state.historyToDate ?? '') ?? from,
      firstDate: from,
      lastDate: DateTime(now.year + 1),
    );
    if (!context.mounted || to == null) return;
    onRangeChanged(_formatDate(from), _formatDate(to));
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _statusLabel(BuildContext context, String status) {
    switch (status) {
      case 'all':
        return 'attendance.all'.tr();
      case 'present':
        return 'attendance.present'.tr();
      case 'absent':
        return 'attendance.absent'.tr();
      case 'permission':
        return 'attendance.permission'.tr();
      case 'leave':
        return 'attendance.leave'.tr();
      case 'weekend':
        return 'attendance.weekend'.tr();
      default:
        return status;
    }
  }
}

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
    final String label = _localized(
      context,
      day.statusLabel,
      day.statusLabelAr,
      null,
      _statusLabel(context, day.status),
    );
    final String dateLabel = _localized(
      context,
      day.dayDateLabel,
      day.dayDateLabelAr,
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

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.keyValue,
    required this.label,
    required this.active,
    required this.icon,
    required this.onPressed,
  });

  final String keyValue;
  final String label;
  final bool active;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: OutlinedButton.icon(
        key: ValueKey<String>(keyValue),
        onPressed: onPressed,
        icon: Icon(icon, size: 14.r),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FontStyles.sansMedium(
            context,
            fontSize: 11.sp,
            color: active ? context.colors.surface : context.colors.textPrimary,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: active
              ? context.colors.surface
              : context.colors.textPrimary,
          backgroundColor: active
              ? context.colors.primary
              : context.colors.surface,
          side: BorderSide(color: context.colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 8.w),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String status;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey<String>('attendance-history-status-$status'),
      color: selected ? context.colors.primary : context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: BorderSide(color: context.colors.border),
      ),
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          child: Text(
            label,
            style: FontStyles.sansMedium(
              context,
              fontSize: 11.sp,
              color: selected
                  ? context.colors.surface
                  : context.colors.textPrimary,
            ),
          ),
        ),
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

class _HistoryErrorBanner extends StatelessWidget {
  const _HistoryErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('attendance-history-error'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: context.colors.warningTint,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              message,
              style: FontStyles.sansRegular(
                context,
                fontSize: 11.sp,
                color: context.colors.warning,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry'.tr(),
              style: FontStyles.sansBold(
                context,
                fontSize: 11.sp,
                color: context.colors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _localized(
  BuildContext context,
  String? value,
  String? arabic,
  String? english,
  String fallback,
) {
  final String languageCode = context.locale.languageCode;
  if (languageCode == 'ar' && arabic != null && arabic.isNotEmpty) {
    return arabic;
  }
  if ((languageCode == 'en' || languageCode == 'fr') &&
      english != null &&
      english.isNotEmpty) {
    return english;
  }
  if (value != null && value.isNotEmpty) return value;
  return fallback;
}
