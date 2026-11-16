import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/home/data/models/check_in_response_model.dart';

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
        DateTime.parse('2026-11-14T09:12:00+02:00'),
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
