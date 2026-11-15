import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'attendance_details_state.dart';

class AttendanceDetailsCubit extends Cubit<AttendanceDetailsState> {
  AttendanceDetailsCubit({
    required AttendanceDetailsState initialState,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(initialState) {
    if (state.isCheckedIn && state.checkInTime != null) {
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        final Duration elapsed = _now().difference(state.checkInTime!);
        if (!isClosed && elapsed >= Duration.zero) {
          emit(state.copyWith(workingDuration: elapsed));
        }
      });
    }
  }

  final DateTime Function() _now;
  Timer? _durationTimer;

  void selectHistory(bool showHistory) {
    emit(
      state.copyWith(showHistory: showHistory, clearExpandedHistoryIndex: true),
    );
  }

  void toggleHistoryRecord(int index) {
    emit(
      state.copyWith(
        expandedHistoryIndex: state.expandedHistoryIndex == index
            ? null
            : index,
        clearExpandedHistoryIndex: state.expandedHistoryIndex == index,
      ),
    );
  }

  void selectNavigationItem(int index) {
    emit(state.copyWith(selectedNavigationIndex: index));
  }

  @override
  Future<void> close() {
    _durationTimer?.cancel();
    return super.close();
  }
}
