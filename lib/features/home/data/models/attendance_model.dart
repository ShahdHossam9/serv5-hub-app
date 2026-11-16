import '../../domain/entities/attendance_entity.dart';
import 'attendance_location_model.dart';
import 'branch_model.dart';

class AttendanceModel {
  const AttendanceModel({
    this.uuid,
    this.date,
    this.checkInTime,
    this.checkOutTime,
    this.status,
    this.statusLabel,
    this.delayMinutes,
    this.checkInLocation,
    this.checkOutLocation,
    this.checkInDistanceMeters,
    this.checkOutDistanceMeters,
    this.createdAt,
    this.updatedAt,
    this.branch,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final dynamic branch = json['branch'];

    return AttendanceModel(
      uuid: _stringValue(json['uuid']),
      date: _dateTimeValue(json['date']),
      checkInTime: _dateTimeValue(json['check_in_time']),
      checkOutTime: _dateTimeValue(json['check_out_time']),
      status: _stringValue(json['status']),
      statusLabel: _stringValue(json['status_label']),
      delayMinutes: _integerValue(json['delay_minutes']),
      checkInLocation: AttendanceLocationModel.fromValue(
        json['check_in_location'],
      ),
      checkOutLocation: AttendanceLocationModel.fromValue(
        json['check_out_location'],
      ),
      checkInDistanceMeters: _doubleValue(json['check_in_distance_meters']),
      checkOutDistanceMeters: _doubleValue(json['check_out_distance_meters']),
      createdAt: _dateTimeValue(json['created_at']),
      updatedAt: _dateTimeValue(json['updated_at']),
      branch: branch is Map
          ? BranchModel.fromJson(Map<String, dynamic>.from(branch))
          : null,
    );
  }

  final String? uuid;
  final DateTime? date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? status;
  final String? statusLabel;
  final int? delayMinutes;
  final AttendanceLocationModel? checkInLocation;
  final AttendanceLocationModel? checkOutLocation;
  final double? checkInDistanceMeters;
  final double? checkOutDistanceMeters;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BranchModel? branch;

  AttendanceEntity toEntity({String? message}) => AttendanceEntity(
    message: message,
    uuid: uuid,
    date: date,
    checkInTime: checkInTime,
    checkOutTime: checkOutTime,
    status: status,
    statusLabel: statusLabel,
    delayMinutes: delayMinutes,
    checkInLocation: checkInLocation?.toEntity(),
    checkOutLocation: checkOutLocation?.toEntity(),
    checkInDistanceMeters: checkInDistanceMeters,
    checkOutDistanceMeters: checkOutDistanceMeters,
    createdAt: createdAt,
    updatedAt: updatedAt,
    branch: branch?.toEntity(),
  );
}

String? _stringValue(dynamic value) => value is String ? value : null;

DateTime? _dateTimeValue(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

int? _integerValue(dynamic value) => value is num ? value.toInt() : null;

double? _doubleValue(dynamic value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}
