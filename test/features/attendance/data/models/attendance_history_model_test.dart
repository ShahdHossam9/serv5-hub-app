import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/attendance_history_model.dart';

void main() {
  test('parses documented history summary and records', () {
    final page = AttendanceHistoryModel.fromJson(_response).toEntity();

    expect(page.summary.totalDays, 13);
    expect(page.summary.presentDays, 9);
    expect(page.summary.lateDays, 1);
    expect(page.summary.absentDays, 0);
    expect(page.summary.permissionDays, 1);
    expect(page.summary.leaveDays, 0);
    expect(page.summary.weekendDays, 2);
    expect(page.summary.totalWorkHours, 72.5);
    expect(page.records, hasLength(3));
    expect(page.records.first.date, '2024-05-13');
    expect(page.records.first.dayName, 'الإثنين');
    expect(page.records.first.dayDateLabel, 'Monday, 13 May');
    expect(page.records.first.timeRange, '08:58 AM - 05:02 PM');
    expect(page.records.first.durationLabel, '8h 04m');
    expect(page.records.first.status, 'present');
    expect(page.records.first.statusLabel, 'Present');
    expect(page.records.first.statusColor, '#10B981');
    expect(page.records.first.statusBg, '#D1FAE5');
    expect(page.records.first.isOff, isFalse);
    expect(page.records[1].isOff, isTrue);
    expect(page.records[1].status, 'weekend');
    expect(page.isEmpty, isFalse);
  });

  test('treats an empty records list as an empty page', () {
    final page = AttendanceHistoryModel.fromJson(<String, dynamic>{
      'success': true,
      'data': <String, dynamic>{
        'summary': <String, dynamic>{},
        'records': <dynamic>[],
      },
    }).toEntity();

    expect(page.isEmpty, isTrue);
    expect(page.summary.totalDays, isNull);
    expect(page.summary.totalWorkHours, isNull);
  });

  test('reads a top-level overview summary with count-style keys', () {
    final page = AttendanceHistoryModel.fromJson(<String, dynamic>{
      'success': true,
      'data': <String, dynamic>{'records': <dynamic>[]},
      'summary': <String, dynamic>{
        'total_records': 77,
        'present_count': 8,
        'late_count': 10,
        'absent_count': 67,
        'leave_count': 2,
        'permission_count': 1,
        'weekend_count': 4,
        'total_work_hours': 1059.53,
      },
    }).toEntity();

    expect(page.summary.totalDays, 77);
    expect(page.summary.presentDays, 8);
    expect(page.summary.lateDays, 10);
    expect(page.summary.absentDays, 67);
    expect(page.summary.leaveDays, 2);
    expect(page.summary.permissionDays, 1);
    expect(page.summary.weekendDays, 4);
    expect(page.summary.totalWorkHours, 1059.53);
  });
}

const Map<String, dynamic> _response = <String, dynamic>{
  'success': true,
  'message': 'Attendance history retrieved successfully.',
  'data': <String, dynamic>{
    'summary': <String, dynamic>{
      'total_days': 13,
      'present_days': 9,
      'late_days': 1,
      'absent_days': 0,
      'permission_days': 1,
      'leave_days': 0,
      'weekend_days': 2,
      'total_work_hours': 72.5,
    },
    'records': <dynamic>[
      <String, dynamic>{
        'id': 101,
        'uuid': '4c94b7a0-bf8c-4a34-8c88-e2eb70c8fca1',
        'date': '2024-05-13',
        'day_name': 'الإثنين',
        'day_date_label': 'Monday, 13 May',
        'time_range': '08:58 AM - 05:02 PM',
        'duration_label': '8h 04m',
        'status': 'present',
        'status_label': 'Present',
        'status_color': '#10B981',
        'status_bg': '#D1FAE5',
        'is_off': false,
      },
      <String, dynamic>{
        'id': null,
        'uuid': null,
        'date': '2024-05-12',
        'day_name': 'الأحد',
        'day_date_label': 'Sunday, 12 May',
        'time_range': 'Weekend',
        'duration_label': '—',
        'status': 'weekend',
        'status_label': 'Off',
        'status_color': '#9CA3AF',
        'status_bg': '#F3F4F6',
        'is_off': true,
      },
      <String, dynamic>{
        'id': 99,
        'uuid': '5f7fb8c8-7377-4a28-bb0c-95c71f2d7f1b',
        'date': '2024-05-10',
        'day_name': 'الجمعة',
        'day_date_label': 'Friday, 10 May',
        'time_range': '09:02 AM - 05:00 PM',
        'duration_label': '7h 58m',
        'status': 'late',
        'status_label': 'Late',
        'status_color': '#F59E0B',
        'status_bg': '#FEF3C7',
        'is_off': false,
      },
    ],
  },
};
