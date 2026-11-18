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
    this.canCheckOut,
    this.checkoutReason,
    this.checkoutEligibleAt,
    this.remainingSeconds,
    this.isWorkingNow,
    this.timerStart,
    this.elapsedSeconds,
    this.formattedElapsed,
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
  final bool? canCheckOut;
  final String? checkoutReason;
  final DateTime? checkoutEligibleAt;
  final int? remainingSeconds;
  final bool? isWorkingNow;
  final DateTime? timerStart;
  final int? elapsedSeconds;
  final String? formattedElapsed;

  bool get isCheckedIn =>
      isWorkingNow ?? (checkInTime != null && checkOutTime == null);

  bool get isComplete => checkInTime != null && checkOutTime != null;
}
