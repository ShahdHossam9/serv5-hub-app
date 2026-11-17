import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/attendance_history_model.dart';

void main() {
  test('parses documented history header, months, rows, and statistics', () {
    final page = AttendanceHistoryModel.fromJson(_response).toEntity();

    expect(page.header.title, 'Details');
    expect(page.header.sectionTitle, 'Previous days');
    expect(page.header.selectedMonth, 'November 2026');
    expect(page.header.selectedMonthAr, 'نوفمبر 2026');
    expect(page.header.selectedMonthKey, '2026-11');
    expect(page.availableMonths, hasLength(3));
    expect(page.availableMonths.first.key, '2026-11');
    expect(page.availableMonths.first.labelAr, 'نوفمبر 2026');
    expect(page.previousDays, hasLength(6));
    expect(page.previousDays.first.status, 'in_progress');
    expect(page.previousDays.first.checkOut, isNull);
    expect(page.previousDays[1].isOff, isTrue);
    expect(page.previousDays[1].statusColor, '#9CA3AF');
    expect(page.previousDays[3].workMinutes, 484);
    expect(page.previousDays[3].workHours, 8.07);
    expect(page.previousDays[4].status, 'permission');
    expect(page.previousDays[5].leaveType, 'Annual Leave');
    expect(page.statistics.totalDays, 16);
    expect(page.statistics.presentDays, 3);
    expect(page.statistics.totalDelayMinutes, 5);
    expect(page.statistics.totalWorkHours, 16.2);
    expect(page.isEmpty, isFalse);
  });

  test('treats an empty previous_days list as an empty page', () {
    final page = AttendanceHistoryModel.fromJson(<String, dynamic>{
      'success': true,
      'data': <String, dynamic>{
        'header': <String, dynamic>{},
        'available_months': <dynamic>[],
        'previous_days': <dynamic>[],
        'statistics': <String, dynamic>{},
      },
    }).toEntity();

    expect(page.isEmpty, isTrue);
    expect(page.availableMonths, isEmpty);
    expect(page.statistics.totalDays, isNull);
  });
}

const Map<String, dynamic> _response = <String, dynamic>{
  'success': true,
  'message': 'Data retrieved successfully.',
  'data': <String, dynamic>{
    'header': <String, dynamic>{
      'title': 'Details',
      'active_tab': 'history',
      'section_title': 'Previous days',
      'selected_month': 'November 2026',
      'selected_month_en': 'November 2026',
      'selected_month_ar': 'نوفمبر 2026',
      'selected_month_key': '2026-11',
    },
    'available_months': <dynamic>[
      <String, dynamic>{
        'key': '2026-11',
        'label': 'November 2026',
        'label_ar': 'نوفمبر 2026',
      },
      <String, dynamic>{
        'key': '2026-10',
        'label': 'October 2026',
        'label_ar': 'أكتوبر 2026',
      },
      <String, dynamic>{
        'key': '2026-09',
        'label': 'September 2026',
        'label_ar': 'سبتمبر 2026',
      },
    ],
    'previous_days': <dynamic>[
      <String, dynamic>{
        'date': '2026-11-16',
        'day_date_label': 'Monday, 16 Nov',
        'day_date_label_ar': 'الإثنين، 16 نوفمبر',
        'time_range': '02:43 PM - In progress',
        'duration_label': '0h 03m',
        'status': 'in_progress',
        'status_label': 'In progress',
        'status_label_ar': 'قيد التنفيذ',
        'status_color': '#3B82F6',
        'status_bg': '#DBEAFE',
        'is_off': false,
        'check_in': '02:43 PM',
        'check_out': null,
      },
      <String, dynamic>{
        'date': '2026-11-15',
        'day_date_label': 'Sunday, 15 Nov',
        'time_range': 'Weekend',
        'duration_label': '—',
        'status': 'weekend',
        'status_label': 'Off',
        'status_label_ar': 'عطلة',
        'status_color': '#9CA3AF',
        'status_bg': '#F3F4F6',
        'is_off': true,
        'check_in': null,
        'check_out': null,
      },
      <String, dynamic>{
        'date': '2026-11-12',
        'day_date_label': 'Thursday, 12 Nov',
        'time_range': 'Absent',
        'duration_label': '—',
        'status': 'absent',
        'status_color': '#EF4444',
        'status_bg': '#FEE2E2',
        'is_off': false,
        'check_in': null,
        'check_out': null,
      },
      <String, dynamic>{
        'date': '2026-11-11',
        'day_date_label': 'Wednesday, 11 Nov',
        'time_range': '08:58 AM - 05:02 PM',
        'duration_label': '8h 04m',
        'status': 'present',
        'status_label': 'Present',
        'status_label_ar': 'حاضر',
        'status_color': '#10B981',
        'status_bg': '#D1FAE5',
        'is_off': false,
        'check_in': '08:58 AM',
        'check_out': '05:02 PM',
        'work_minutes': 484,
        'work_hours': 8.07,
      },
      <String, dynamic>{
        'date': '2026-11-09',
        'day_date_label': 'Monday, 09 Nov',
        'time_range': '10:00 AM - 12:00 PM',
        'duration_label': '2h 00m',
        'status': 'permission',
        'is_off': false,
        'check_in': null,
        'check_out': null,
      },
      <String, dynamic>{
        'date': '2026-11-05',
        'day_date_label': 'Thursday, 05 Nov',
        'time_range': 'Annual Leave',
        'duration_label': '—',
        'status': 'leave',
        'is_off': true,
        'leave_type': 'Annual Leave',
      },
    ],
    'statistics': <String, dynamic>{
      'total_days': 16,
      'present_days': 3,
      'late_days': 1,
      'absent_days': 4,
      'permission_days': 1,
      'leave_days': 1,
      'weekend_days': 7,
      'total_delay_minutes': 5,
      'total_work_minutes': 972,
      'total_work_hours': 16.2,
    },
  },
};
