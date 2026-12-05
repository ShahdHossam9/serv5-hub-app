import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_entity.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/check_in_state.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(
        HomeState(greetingPeriod: greetingPeriodFor((now ?? DateTime.now)())),
      );

  final DateTime Function() _now;
  Timer? _timer;
  Duration _elapsedBase = Duration.zero;
  DateTime? _elapsedCapturedAt;

  void setUserName(String name) {
    final String normalizedName = name.trim();
    if (normalizedName.isEmpty || normalizedName == state.userName) return;
    emit(state.copyWith(userName: normalizedName));
  }

  void recordAttendance(
    AttendanceEntity? attendance, {
    AttendanceAction? completedAction,
  }) {
    final DateTime? checkInTime = attendance?.checkInTime;
    final DateTime? checkOutTime = attendance?.checkOutTime;
    final bool hasAttendance =
        checkInTime != null || checkOutTime != null || completedAction != null;
    final bool isCheckedIn = switch (completedAction) {
      AttendanceAction.checkIn => true,
      AttendanceAction.checkOut => false,
      null => attendance?.isCheckedIn ?? false,
    };
    final DateTime? endedAt = checkOutTime ?? (isCheckedIn ? _now() : null);
    final Duration elapsed = checkInTime == null || endedAt == null
        ? Duration.zero
        : endedAt.difference(checkInTime);
    final int? elapsedSeconds = attendance?.elapsedSeconds;
    final Duration workingDuration = elapsedSeconds != null
        ? Duration(seconds: elapsedSeconds)
        : elapsed.isNegative
        ? Duration.zero
        : elapsed;
    _elapsedBase = workingDuration;
    _elapsedCapturedAt = _now();
    _timer?.cancel();
    emit(
      state.copyWith(
        hasAttendance: hasAttendance,
        isCheckedIn: isCheckedIn,
        checkInTime: checkInTime,
        clearCheckInTime: checkInTime == null,
        checkOutTime: checkOutTime,
        clearCheckOutTime: checkOutTime == null,
        attendanceRecord: attendance,
        clearAttendanceRecord: attendance == null,
        workingDuration: workingDuration,
      ),
    );
    if (!isCheckedIn || (checkInTime == null && elapsedSeconds == null)) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final DateTime? capturedAt = _elapsedCapturedAt;
      if (capturedAt == null || isClosed) return;
      final Duration duration = _now().difference(capturedAt);
      emit(
        state.copyWith(
          workingDuration: duration.isNegative
              ? _elapsedBase
              : _elapsedBase + duration,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
