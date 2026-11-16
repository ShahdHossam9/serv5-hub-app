import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/attendance_entity.dart';
import 'check_in_state.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const HomeState());

  final DateTime Function() _now;
  Timer? _timer;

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
    final Duration workingDuration = elapsed.isNegative
        ? Duration.zero
        : elapsed;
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
    if (!isCheckedIn || checkInTime == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final DateTime? startedAt = state.checkInTime;
      if (startedAt == null || isClosed) return;
      final Duration duration = _now().difference(startedAt);
      emit(
        state.copyWith(
          workingDuration: duration.isNegative ? Duration.zero : duration,
        ),
      );
    });
  }

  void selectNavigationItem(int index) {
    emit(state.copyWith(selectedNavigationIndex: index));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
