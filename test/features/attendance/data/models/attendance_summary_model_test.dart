import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/attendance_summary_model.dart';

void main() {
  test('restores today record from the existing summary response', () {
    final DateTime today = DateTime(2026, 11, 15);
    final AttendanceSummaryModel summary = AttendanceSummaryModel.fromJson(
      <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'records': <Map<String, dynamic>>[
            <String, dynamic>{
              'date': '2026-11-14',
              'check_in_time': '2026-11-14T09:00:00+02:00',
              'check_out_time': '2026-11-14T17:00:00+02:00',
            },
            <String, dynamic>{
              'date': '2026-11-15',
              'check_in_time': '2026-11-15T09:10:00+02:00',
              'check_out_time': null,
            },
          ],
        },
      },
      date: today,
    );

    expect(summary.todayAttendance?.checkInTime, isNotNull);
    expect(summary.todayAttendance?.checkOutTime, isNull);
    expect(
      summary.todayAttendance?.checkInTime,
      DateTime.parse('2026-11-15T09:10:00+02:00').toLocal(),
    );
  });

  test('returns no record when the report has no attendance for today', () {
    final AttendanceSummaryModel summary = AttendanceSummaryModel.fromJson(
      <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{'records': <dynamic>[]},
      },
      date: DateTime(2026, 11, 15),
    );

    expect(summary.todayAttendance, isNull);
  });
}
