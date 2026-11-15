import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const HomeState());

  final DateTime Function() _now;
  Timer? _timer;

  void toggleAttendance() {
    if (state.isCheckedIn) {
      final DateTime checkOutTime = _now();
      final DateTime? checkInTime = state.checkInTime;
      _timer?.cancel();
      _timer = null;
      emit(
        state.copyWith(
          isCheckedIn: false,
          checkOutTime: checkOutTime,
          workingDuration: checkInTime == null
              ? state.workingDuration
              : checkOutTime.difference(checkInTime),
        ),
      );
      return;
    }

    final DateTime checkInTime = _now();
    emit(
      state.copyWith(
        isCheckedIn: true,
        checkInTime: checkInTime,
        clearCheckOutTime: true,
        workingDuration: Duration.zero,
      ),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final DateTime? startedAt = state.checkInTime;
      if (startedAt == null || isClosed) return;
      emit(state.copyWith(workingDuration: _now().difference(startedAt)));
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
