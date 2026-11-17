import '../../domain/entities/attendance_entity.dart';

class HomeState {
  const HomeState({
    this.hasAttendance = false,
    this.isCheckedIn = false,
    this.checkInTime,
    this.checkOutTime,
    this.attendanceRecord,
    this.workingDuration = Duration.zero,
    this.selectedNavigationIndex = 0,
  });

  final bool hasAttendance;
  final bool isCheckedIn;
  bool get isCheckedOut => hasAttendance && !isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final AttendanceEntity? attendanceRecord;
  final Duration workingDuration;
  final int selectedNavigationIndex;

  HomeState copyWith({
    bool? hasAttendance,
    bool? isCheckedIn,
    DateTime? checkInTime,
    bool clearCheckInTime = false,
    DateTime? checkOutTime,
    bool clearCheckOutTime = false,
    AttendanceEntity? attendanceRecord,
    bool clearAttendanceRecord = false,
    Duration? workingDuration,
    int? selectedNavigationIndex,
  }) {
    return HomeState(
      hasAttendance: hasAttendance ?? this.hasAttendance,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      checkInTime: clearCheckInTime ? null : checkInTime ?? this.checkInTime,
      checkOutTime: clearCheckOutTime
          ? null
          : checkOutTime ?? this.checkOutTime,
      attendanceRecord: clearAttendanceRecord
          ? null
          : attendanceRecord ?? this.attendanceRecord,
      workingDuration: workingDuration ?? this.workingDuration,
      selectedNavigationIndex:
          selectedNavigationIndex ?? this.selectedNavigationIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeState &&
          hasAttendance == other.hasAttendance &&
          isCheckedIn == other.isCheckedIn &&
          checkInTime == other.checkInTime &&
          checkOutTime == other.checkOutTime &&
          attendanceRecord == other.attendanceRecord &&
          workingDuration == other.workingDuration &&
          selectedNavigationIndex == other.selectedNavigationIndex;

  @override
  int get hashCode => Object.hash(
    hasAttendance,
    isCheckedIn,
    checkInTime,
    checkOutTime,
    attendanceRecord,
    workingDuration,
    selectedNavigationIndex,
  );
}
