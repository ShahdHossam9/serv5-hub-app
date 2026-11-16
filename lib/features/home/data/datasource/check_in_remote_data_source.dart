import '../../../../core/failure/failures.dart';
import '../../../../core/network/api_end_points.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/attendance_entity.dart';
import 'attendance_device_service.dart';
import '../models/check_in_request_model.dart';
import '../models/check_in_response_model.dart';
import '../models/attendance_summary_model.dart';

abstract class CheckInRemoteDataSource {
  Future<AttendanceEntity> checkIn();
  Future<AttendanceEntity> checkOut();
  Future<AttendanceEntity?> getTodayAttendance(DateTime date);
}

class CheckInRemoteDataSourceImpl implements CheckInRemoteDataSource {
  const CheckInRemoteDataSourceImpl(this._apiService, this._deviceService);

  final ApiService _apiService;
  final AttendanceDeviceService _deviceService;

  @override
  Future<AttendanceEntity> checkIn() async {
    return _submitAttendance(
      endpoint: ApisEndpoints.checkIn,
      defaultFailureMessage: 'Check-in failed.',
    );
  }

  @override
  Future<AttendanceEntity> checkOut() async {
    return _submitAttendance(
      endpoint: ApisEndpoints.checkOut,
      defaultFailureMessage: 'Check-out failed.',
    );
  }

  Future<AttendanceEntity> _submitAttendance({
    required String endpoint,
    required String defaultFailureMessage,
  }) async {
    final CheckInRequestModel request = await _deviceService.createRequest();
    final result = await _apiService.post(
      urlEndPoint: endpoint,
      data: request.toJson(),
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is! Map) {
        throw const ServerFailure('Invalid attendance response.');
      }

      final CheckInResponseModel model = CheckInResponseModel.fromJson(
        Map<String, dynamic>.from(response),
      );
      if (model.success != true) {
        throw ServerFailure(
          model.message?.trim().isNotEmpty == true
              ? model.message!
              : defaultFailureMessage,
        );
      }
      final attendance = model.attendance;
      if (attendance == null) {
        throw const ServerFailure('Invalid attendance response.');
      }

      return attendance.toEntity(message: model.message);
    });
  }

  @override
  Future<AttendanceEntity?> getTodayAttendance(DateTime date) async {
    final String dateString =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final result = await _apiService.get(
      urlEndPoint: ApisEndpoints.attendanceSummary,
      queryParameters: <String, dynamic>{
        'start_date': dateString,
        'end_date': dateString,
      },
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is! Map) {
        throw const ServerFailure('Invalid attendance summary response.');
      }
      final Map<String, dynamic> json = Map<String, dynamic>.from(response);
      if (json['success'] == false) {
        final dynamic message = json['message'];
        throw ServerFailure(
          message is String && message.trim().isNotEmpty
              ? message
              : 'Unable to load today attendance.',
        );
      }
      if (json['success'] != true) {
        throw const ServerFailure('Invalid attendance summary response.');
      }
      return AttendanceSummaryModel.fromJson(
        json,
        date: date,
      ).todayAttendance?.toEntity(
        message: json['message'] is String ? json['message'] as String : null,
      );
    });
  }
}
