import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/attendance_overview_model.dart';

void main() {
  test(
    'parses the verified all employees response and nested hourly details',
    () {
      final page = AttendanceOverviewModel.fromJson(_allEmployees).toEntity();
      expect(page.records, hasLength(1));
      final record = page.records.single;
      expect(record.employee.role, 'super_admin');
      expect(record.employee.branchName, 'Serv5 Mansoura HQ');
      expect(record.hourlyDetails?.breakdown.single.status, 'in_progress');
      expect(record.workHours, 0.02);
      expect(page.summary.totalRecords, 77);
      expect(page.summary.totalWorkMinutes, 63572);
      expect(page.safeSummaryWorkMinutes, isNull);
      expect(page.safeSummaryWorkHours, isNull);
      expect(page.safeFormattedWorkTime, isNull);
      expect(page.pagination.lastPage, 6);
      expect(page.filters.employeeId, isNull);
    },
  );

  test('parses verified employee response and null attendance values', () {
    final page = AttendanceOverviewModel.fromJson(_employee).toEntity();
    final record = page.records.single;
    expect(page.filters.employeeId, '4');
    expect(page.summary.absentCount, 7);
    expect(page.safeSummaryWorkMinutes, 0);
    expect(page.safeSummaryWorkHours, 0);
    expect(record.employee.email, isNull);
    expect(record.checkIn, isNull);
    expect(record.checkOutTime, isNull);
    expect(record.hourlyDetails, isNull);
    expect(record.workMinutes, 0);
  });

  test('keeps malformed and non-finite numeric values unknown', () {
    final page = AttendanceOverviewModel.fromJson(<String, dynamic>{
      'success': true,
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          'employee': <String, dynamic>{'id': 4},
          'work_minutes': 'invalid',
          'work_hours': 'NaN',
          'delay_minutes': 1.5,
        },
      ],
      'summary': <String, dynamic>{
        'total_records': 2.5,
        'present_count': 'invalid',
        'total_delay_minutes': 'invalid',
        'total_work_minutes': 'invalid',
        'total_work_hours': 'Infinity',
      },
      'meta': <String, dynamic>{
        'pagination': <String, dynamic>{'current_page': 1, 'last_page': 1},
        'filters': <String, dynamic>{'employee_id': 4},
      },
    }).toEntity();

    expect(page.summary.totalRecords, isNull);
    expect(page.summary.presentCount, isNull);
    expect(page.summary.totalDelayMinutes, isNull);
    expect(page.summary.totalWorkMinutes, isNull);
    expect(page.summary.totalWorkHours, isNull);
    expect(page.records.single.delayMinutes, isNull);
    expect(page.records.single.workMinutes, isNull);
    expect(page.records.single.workHours, isNull);
    expect(page.safeSummaryWorkHours, isNull);
  });
}

final Map<String, dynamic> _allEmployees = <String, dynamic>{
  'success': true,
  'message': 'Attendance overview retrieved successfully.',
  'data': <Map<String, dynamic>>[
    <String, dynamic>{
      'date': '2026-12-09',
      'day_name': 'Wednesday',
      'status': 'late',
      'status_label': 'Late',
      'employee': <String, dynamic>{
        'id': 1,
        'uuid': '00950ea8-6ea0-4dfa-be0f-32c919368a23',
        'name': 'System Administrator',
        'email': 'admin@serv5.com',
        'employee_code': 'EMP-0000',
        'role': 'super_admin',
        'branch': <String, dynamic>{'name': 'Serv5 Mansoura HQ'},
      },
      'check_in': '12:50 PM',
      'check_out': null,
      'check_in_time': '2026-12-09T12:50:02+02:00',
      'check_out_time': null,
      'delay_minutes': 230,
      'work_minutes': 1,
      'work_hours': 0.02,
      'hourly_details': <String, dynamic>{
        'total_minutes': 1,
        'total_hours': 0.02,
        'hours': 0,
        'minutes': 1,
        'formatted': '0h 01m',
        'required_daily_minutes': 300,
        'remaining_minutes': 299,
        'overtime_minutes': 0,
        'overtime_hours': 0,
        'hourly_breakdown': <Map<String, dynamic>>[
          <String, dynamic>{
            'hour': 1,
            'from': '12:50 PM',
            'to': '12:52 PM',
            'minutes': 1,
            'status': 'in_progress',
          },
        ],
      },
      'note': null,
    },
  ],
  'summary': <String, dynamic>{
    'total_records': 77,
    'present_count': 8,
    'in_progress_count': 2,
    'late_count': 10,
    'absent_count': 67,
    'leave_count': 0,
    'permission_count': 0,
    'total_delay_minutes': 2098,
    'total_work_minutes': 63572,
    'total_work_hours': 1059.53,
    'formatted_work_time': '1059h 32m',
    'formatted_delay_time': '34h 58m',
  },
  'meta': <String, dynamic>{
    'pagination': <String, dynamic>{
      'current_page': 1,
      'last_page': 6,
      'per_page': 15,
      'total': 77,
    },
    'filters': <String, dynamic>{
      'from_date': '2026-12-01',
      'to_date': '2026-12-09',
      'status': 'all',
      'employee_id': null,
      'branch_id': null,
    },
  },
};

final Map<String, dynamic> _employee = <String, dynamic>{
  'success': true,
  'message': 'Attendance overview retrieved successfully.',
  'data': <Map<String, dynamic>>[
    <String, dynamic>{
      'date': '2026-12-01',
      'day_name': 'Tuesday',
      'status': 'absent',
      'status_label': 'Absent',
      'employee': <String, dynamic>{
        'id': 4,
        'name': 'Maryam Tarek',
        'employee_code': 'EMP-0003',
      },
      'check_in': null,
      'check_out': null,
      'check_in_time': null,
      'check_out_time': null,
      'delay_minutes': 0,
      'work_minutes': 0,
      'work_hours': 0,
      'hourly_details': null,
      'note': null,
    },
  ],
  'summary': <String, dynamic>{
    'total_records': 7,
    'present_count': 0,
    'in_progress_count': 0,
    'late_count': 0,
    'absent_count': 7,
    'leave_count': 0,
    'permission_count': 0,
    'total_delay_minutes': 0,
    'total_work_minutes': 0,
    'total_work_hours': 0,
    'formatted_work_time': '0h 00m',
    'formatted_delay_time': '0h 00m',
  },
  'meta': <String, dynamic>{
    'pagination': <String, dynamic>{
      'current_page': 1,
      'last_page': 1,
      'per_page': 15,
      'total': 7,
    },
    'filters': <String, dynamic>{
      'from_date': '2026-12-01',
      'to_date': '2026-12-09',
      'status': 'all',
      'employee_id': '4',
      'branch_id': null,
    },
  },
};
