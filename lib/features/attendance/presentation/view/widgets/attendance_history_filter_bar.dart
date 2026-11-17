import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/theming/app_colors_extension.dart';
import '../../../../../core/theming/font_styles.dart';
import '../../../../../core/widgets/dropdowns/app_dropdown_menu.dart';
import '../../../domain/entities/attendance_history_entity.dart';
import '../../manager/attendance_details_state.dart';
import 'attendance_formatters.dart';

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
          label: localizedAttendanceValue(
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
