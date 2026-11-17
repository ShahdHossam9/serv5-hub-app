class AttendanceHistoryPageEntity {
  const AttendanceHistoryPageEntity({
    required this.header,
    required this.availableMonths,
    required this.previousDays,
    required this.statistics,
  });

  final AttendanceHistoryHeaderEntity header;
  final List<AttendanceHistoryMonthEntity> availableMonths;
  final List<AttendanceHistoryDayEntity> previousDays;
  final AttendanceHistoryStatisticsEntity statistics;

  bool get isEmpty => previousDays.isEmpty;
}

class AttendanceHistoryHeaderEntity {
  const AttendanceHistoryHeaderEntity({
    this.title,
    this.titleAr,
    this.titleEn,
    this.activeTab,
    this.sectionTitle,
    this.sectionTitleAr,
    this.sectionTitleEn,
    this.selectedMonth,
    this.selectedMonthAr,
    this.selectedMonthEn,
    this.selectedMonthKey,
  });

  final String? title;
  final String? titleAr;
  final String? titleEn;
  final String? activeTab;
  final String? sectionTitle;
  final String? sectionTitleAr;
  final String? sectionTitleEn;
  final String? selectedMonth;
  final String? selectedMonthAr;
  final String? selectedMonthEn;
  final String? selectedMonthKey;
}

class AttendanceHistoryMonthEntity {
  const AttendanceHistoryMonthEntity({
    required this.key,
    this.label,
    this.labelAr,
    this.labelEn,
  });

  final String key;
  final String? label;
  final String? labelAr;
  final String? labelEn;
}

class AttendanceHistoryDayEntity {
  const AttendanceHistoryDayEntity({
    this.date,
    this.dayDateLabel,
    this.dayDateLabelAr,
    this.timeRange,
    this.durationLabel,
    this.status,
    this.statusLabel,
    this.statusLabelAr,
    this.statusColor,
    this.statusBg,
    this.isOff = false,
    this.checkIn,
    this.checkOut,
    this.workMinutes,
    this.workHours,
    this.leaveType,
  });

  final String? date;
  final String? dayDateLabel;
  final String? dayDateLabelAr;
  final String? timeRange;
  final String? durationLabel;
  final String? status;
  final String? statusLabel;
  final String? statusLabelAr;
  final String? statusColor;
  final String? statusBg;
  final bool isOff;
  final String? checkIn;
  final String? checkOut;
  final num? workMinutes;
  final num? workHours;
  final String? leaveType;
}

class AttendanceHistoryStatisticsEntity {
  const AttendanceHistoryStatisticsEntity({
    this.totalDays,
    this.presentDays,
    this.lateDays,
    this.absentDays,
    this.permissionDays,
    this.leaveDays,
    this.weekendDays,
    this.totalDelayMinutes,
    this.totalWorkMinutes,
    this.totalWorkHours,
  });

  final num? totalDays;
  final num? presentDays;
  final num? lateDays;
  final num? absentDays;
  final num? permissionDays;
  final num? leaveDays;
  final num? weekendDays;
  final num? totalDelayMinutes;
  final num? totalWorkMinutes;
  final num? totalWorkHours;
}
