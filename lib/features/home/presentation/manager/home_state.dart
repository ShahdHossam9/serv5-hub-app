import 'package:serv5_hub/features/attendance/domain/entities/attendance_entity.dart';

enum HomeGreetingPeriod { morning, afternoon, evening }

HomeGreetingPeriod greetingPeriodFor(DateTime now) {
  final int hour = now.hour;
  if (hour >= 5 && hour < 12) return HomeGreetingPeriod.morning;
  if (hour >= 12 && hour < 18) return HomeGreetingPeriod.afternoon;
  return HomeGreetingPeriod.evening;
}

class HomeState {
  const HomeState({
    this.hasAttendance = false,
    this.isCheckedIn = false,
    this.checkInTime,
    this.checkOutTime,
    this.attendanceRecord,
    this.workingDuration = Duration.zero,
    this.userName,
    this.greetingPeriod = HomeGreetingPeriod.morning,
  });

  final bool hasAttendance;
  final bool isCheckedIn;
  bool get isCheckedOut => hasAttendance && !isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final AttendanceEntity? attendanceRecord;
  final Duration workingDuration;
  final String? userName;
  final HomeGreetingPeriod greetingPeriod;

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
    String? userName,
    bool clearUserName = false,
    HomeGreetingPeriod? greetingPeriod,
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
      userName: clearUserName ? null : userName ?? this.userName,
      greetingPeriod: greetingPeriod ?? this.greetingPeriod,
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
          userName == other.userName &&
          greetingPeriod == other.greetingPeriod;

  @override
  int get hashCode => Object.hash(
    hasAttendance,
    isCheckedIn,
    checkInTime,
    checkOutTime,
    attendanceRecord,
    workingDuration,
    userName,
    greetingPeriod,
  );
}
