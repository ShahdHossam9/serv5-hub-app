import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/check_in_response_model.dart';

void main() {
  group('CheckInResponseModel', () {
    test('parses nullable attendance and branch data', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{
          'success': true,
          'message': 'Attendance recorded.',
          'data': <String, dynamic>{
            'uuid': 'c79fbe54-954a-44fe-932d-304a434c44a2',
            'date': '2026-11-14',
            'check_in_time': '2026-11-14T09:12:00+02:00',
            'check_out_time': null,
            'status': 'late',
            'status_label': 'Late',
            'delay_minutes': null,
            'check_in_location': <String, dynamic>{
              'latitude': 30.04442,
              'longitude': 31.235712,
            },
            'check_out_location': null,
            'check_in_distance_meters': null,
            'check_out_distance_meters': null,
            'branch': <String, dynamic>{
              'name': 'Cairo Main Branch',
              'code': 'CAI-01',
              'lat': null,
              'lng': null,
              'radius_meters': 200,
            },
            'created_at': null,
            'updated_at': null,
          },
        },
      );

      expect(response.success, isTrue);
      expect(response.message, 'Attendance recorded.');
      expect(response.attendance?.checkOutTime, isNull);
      expect(response.attendance?.delayMinutes, isNull);
      expect(response.attendance?.checkInDistanceMeters, isNull);
      expect(response.attendance?.branch?.name, 'Cairo Main Branch');
      expect(response.attendance?.branch?.latitude, isNull);
      expect(response.attendance?.branch?.longitude, isNull);
      expect(response.attendance?.branch?.radiusMeters, 200);
      expect(response.attendance?.checkInLocation?.latitude, 30.04442);
      expect(
        response.attendance?.toEntity(message: response.message).checkInTime,
        DateTime.parse('2026-11-14T09:12:00+02:00').toLocal(),
      );
    });

    test('parses documented attendance fields and working card fallback', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{
          'success': true,
          'message': 'تم تسجيل الحضور بنجاح.',
          'data': <String, dynamic>{
            'id': 16,
            'date': '2026-11-16',
            'check_in': '09:07 AM',
            'check_out': '--:--',
            'status': 'in_progress',
            'status_label': 'قيد التنفيذ',
            'status_color': '#3B82F6',
            'attendance_details': <String, dynamic>{
              'attendance_status': 'in_progress',
              'attendance_status_label': 'In progress',
              'attendance_status_label_ar': 'قيد التنفيذ',
            },
            'working_card': <String, dynamic>{
              'branch_info': 'Checked in at Serv5 Mansoura HQ',
              'branch_info_ar': 'تم تسجيل الحضور في Serv5 Mansoura HQ',
              'timer_start': '2026-11-16T09:07:00Z',
            },
          },
        },
      );

      expect(response.success, isTrue);
      expect(response.attendance?.date, DateTime.tryParse('2026-11-16'));
      expect(
        response.attendance?.checkInTime,
        DateTime.parse('2026-11-16T09:07:00Z').toLocal(),
      );
      expect(response.attendance?.checkOutTime, isNull);
      expect(response.attendance?.status, 'in_progress');
      expect(response.attendance?.statusLabel, 'قيد التنفيذ');
      expect(
        response.attendance?.branch?.name,
        'Checked in at Serv5 Mansoura HQ',
      );
    });

    test('keeps legacy check-in and check-out time parsing', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'date': '2026-11-14',
            'check_in_time': '2026-11-14T09:12:00+02:00',
            'check_out_time': '2026-11-14T17:00:00+02:00',
          },
        },
      );

      expect(
        response.attendance?.checkInTime,
        DateTime.parse('2026-11-14T09:12:00+02:00').toLocal(),
      );
      expect(
        response.attendance?.checkOutTime,
        DateTime.parse('2026-11-14T17:00:00+02:00').toLocal(),
      );
    });

    test('normalizes UTC attendance timestamps to local time', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{'check_in_time': '2026-11-16T09:07:00Z'},
        },
      );
      final DateTime checkInTime = response.attendance!.checkInTime!;
      final DateTime routedTime = DateTime.fromMillisecondsSinceEpoch(
        checkInTime.millisecondsSinceEpoch,
      );

      expect(checkInTime.isUtc, isFalse);
      expect(checkInTime.hour, routedTime.hour);
      expect(
        checkInTime.millisecondsSinceEpoch,
        DateTime.parse('2026-11-16T09:07:00Z').millisecondsSinceEpoch,
      );
    });

    test('accepts success responses with missing nullable data', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{'success': true, 'message': 'Recorded.'},
      );

      expect(response.attendance, isNull);
    });

    test('preserves failure message without parsing failure data', () {
      final CheckInResponseModel response = CheckInResponseModel.fromJson(
        <String, dynamic>{
          'success': false,
          'message': 'Attendance is already recorded.',
          'data': <String, dynamic>{'error': 'already_checked_in'},
        },
      );

      expect(response.success, isFalse);
      expect(response.message, 'Attendance is already recorded.');
      expect(response.attendance, isNull);
    });
  });
}
