import 'attendance_location_entity.dart';
import 'branch_entity.dart';

class AttendanceEntity {
  const AttendanceEntity({
    this.message,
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

  final String? message;
  final String? uuid;
  final DateTime? date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? status;
  final String? statusLabel;
  final int? delayMinutes;
  final AttendanceLocationEntity? checkInLocation;
  final AttendanceLocationEntity? checkOutLocation;
  final double? checkInDistanceMeters;
  final double? checkOutDistanceMeters;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final BranchEntity? branch;

  bool get isCheckedIn => checkInTime != null && checkOutTime == null;

  bool get isComplete => checkInTime != null && checkOutTime != null;
}
