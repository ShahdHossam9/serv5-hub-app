import '../../domain/entities/attendance_history_entity.dart';

class AttendanceHistoryModel {
  const AttendanceHistoryModel(this.page);

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    final dynamic dataValue = json['data'];
    final dynamic nestedData = dataValue is Map ? dataValue['data'] : null;
    final Map<String, dynamic> data = _map(nestedData ?? dataValue);
    final Map<String, dynamic> header = _map(data['header']);
    final Map<String, dynamic> statistics = _map(data['statistics']);

    final List<AttendanceHistoryMonthEntity> months =
        _list(data['available_months'])
            .map((dynamic item) {
              final Map<String, dynamic> month = _map(item);
              final String? key = _string(month['key']);
              if (key == null || key.isEmpty) return null;
              return AttendanceHistoryMonthEntity(
                key: key,
                label: _string(month['label']),
                labelAr: _string(month['label_ar']),
                labelEn: _string(month['label_en']),
              );
            })
            .whereType<AttendanceHistoryMonthEntity>()
            .toList();

    final List<AttendanceHistoryDayEntity> days = _list(data['previous_days'])
        .map((dynamic item) {
          final Map<String, dynamic> day = _map(item);
          return AttendanceHistoryDayEntity(
            date: _string(day['date']),
            dayDateLabel: _string(day['day_date_label']),
            dayDateLabelAr: _string(day['day_date_label_ar']),
            timeRange: _string(day['time_range']),
            durationLabel: _string(day['duration_label']),
            status: _string(day['status']),
            statusLabel: _string(day['status_label']),
            statusLabelAr: _string(day['status_label_ar']),
            statusColor: _string(day['status_color']),
            statusBg: _string(day['status_bg']),
            isOff: _bool(day['is_off']),
            checkIn: _string(day['check_in']),
            checkOut: _string(day['check_out']),
            workMinutes: _num(day['work_minutes']),
            workHours: _num(day['work_hours']),
            leaveType: _string(day['leave_type']),
          );
        })
        .toList();

    return AttendanceHistoryModel(
      AttendanceHistoryPageEntity(
        header: AttendanceHistoryHeaderEntity(
          title: _string(header['title']),
          titleAr: _string(header['title_ar']),
          titleEn: _string(header['title_en']),
          activeTab: _string(header['active_tab']),
          sectionTitle: _string(header['section_title']),
          sectionTitleAr: _string(header['section_title_ar']),
          sectionTitleEn: _string(header['section_title_en']),
          selectedMonth: _string(header['selected_month']),
          selectedMonthAr: _string(header['selected_month_ar']),
          selectedMonthEn: _string(header['selected_month_en']),
          selectedMonthKey: _string(header['selected_month_key']),
        ),
        availableMonths: months,
        previousDays: days,
        statistics: AttendanceHistoryStatisticsEntity(
          totalDays: _num(statistics['total_days']),
          presentDays: _num(statistics['present_days']),
          lateDays: _num(statistics['late_days']),
          absentDays: _num(statistics['absent_days']),
          permissionDays: _num(statistics['permission_days']),
          leaveDays: _num(statistics['leave_days']),
          weekendDays: _num(statistics['weekend_days']),
          totalDelayMinutes: _num(statistics['total_delay_minutes']),
          totalWorkMinutes: _num(statistics['total_work_minutes']),
          totalWorkHours: _num(statistics['total_work_hours']),
        ),
      ),
    );
  }

  final AttendanceHistoryPageEntity page;

  AttendanceHistoryPageEntity toEntity() => page;
}

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<dynamic> _list(dynamic value) => value is List ? value : <dynamic>[];

String? _string(dynamic value) => value is String ? value : null;

bool _bool(dynamic value) => value is bool ? value : false;

num? _num(dynamic value) {
  if (value is num) return value;
  return value is String ? num.tryParse(value) : null;
}
