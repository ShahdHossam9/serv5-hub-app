import 'attendance_model.dart';

class CheckInResponseModel {
  const CheckInResponseModel({this.success, this.message, this.attendance});

  factory CheckInResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    final dynamic nestedAttendance = data is Map
        ? (data['attendance'] ?? data['record'])
        : null;
    final dynamic rawAttendance = nestedAttendance is Map
        ? nestedAttendance
        : data is Map &&
              (data.containsKey('check_in_time') ||
                  data.containsKey('check_out_time') ||
                  data.containsKey('date'))
        ? data
        : json;

    return CheckInResponseModel(
      success: json['success'] is bool ? json['success'] as bool : null,
      message: json['message'] is String ? json['message'] as String : null,
      attendance:
          rawAttendance.containsKey('check_in_time') ||
              rawAttendance.containsKey('check_out_time') ||
              rawAttendance.containsKey('date')
          ? AttendanceModel.fromJson(
              Map<String, dynamic>.from(rawAttendance as Map),
            )
          : null,
    );
  }

  final bool? success;
  final String? message;
  final AttendanceModel? attendance;
}
