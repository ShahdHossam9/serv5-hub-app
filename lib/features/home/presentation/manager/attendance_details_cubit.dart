import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/attendance_history_entity.dart';
import '../../domain/usecases/get_attendance_history_usecase.dart';
import 'attendance_details_state.dart';

class AttendanceDetailsCubit extends Cubit<AttendanceDetailsState> {
  AttendanceDetailsCubit({
    required AttendanceDetailsState initialState,
    required this.getAttendanceHistoryUseCase,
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

  final GetAttendanceHistoryUseCase getAttendanceHistoryUseCase;
  final DateTime Function() _now;
  Timer? _durationTimer;
  bool _isLoadingHistory = false;

  void selectHistory(bool showHistory, {String? languageCode}) {
    emit(state.copyWith(showHistory: showHistory));
    if (showHistory &&
        !state.hasLoadedHistory &&
        !state.isHistoryLoading &&
        languageCode != null) {
      unawaited(loadHistory(languageCode: languageCode));
    }
  }

  void selectNavigationItem(int index) {
    emit(state.copyWith(selectedNavigationIndex: index));
  }

  Future<void> loadHistory({required String languageCode}) async {
    if (_isLoadingHistory) return;
    _isLoadingHistory = true;
    emit(
      state.copyWith(isHistoryLoading: true, clearHistoryErrorMessage: true),
    );

    try {
      final result = await getAttendanceHistoryUseCase(
        month: state.selectedHistoryMonth,
        date: state.selectedHistoryDate,
        fromDate: state.historyFromDate,
        toDate: state.historyToDate,
        status: state.selectedHistoryStatus,
        languageCode: languageCode,
      );
      if (isClosed) return;
      result.fold(
        (Failure failure) {
          emit(
            state.copyWith(
              isHistoryLoading: false,
              historyErrorMessage: failure.errorMessage,
            ),
          );
        },
        (AttendanceHistoryPageEntity page) {
          emit(
            state.copyWith(
              isHistoryLoading: false,
              historyPage: page,
              hasLoadedHistory: true,
              clearHistoryErrorMessage: true,
              selectedHistoryMonth:
                  state.selectedHistoryMonth ?? page.header.selectedMonthKey,
            ),
          );
        },
      );
    } on Exception catch (exception) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isHistoryLoading: false,
            historyErrorMessage: ServerFailure(exception.toString())
                .errorMessage,
          ),
        );
      }
    } finally {
      _isLoadingHistory = false;
    }
  }

  Future<void> selectHistoryMonth(
    String? month, {
    required String languageCode,
  }) async {
    final String? normalized = _normalizedFilter(month);
    if (normalized == state.selectedHistoryMonth &&
        state.selectedHistoryDate == null &&
        state.historyFromDate == null &&
        state.historyToDate == null) {
      return;
    }
    emit(
      state.copyWith(
        selectedHistoryMonth: normalized,
        clearSelectedHistoryMonth: normalized == null,
        clearSelectedHistoryDate: true,
        clearHistoryFromDate: true,
        clearHistoryToDate: true,
      ),
    );
    await loadHistory(languageCode: languageCode);
  }

  Future<void> selectHistoryStatus(
    String status, {
    required String languageCode,
  }) async {
    if (status == state.selectedHistoryStatus) return;
    emit(state.copyWith(selectedHistoryStatus: status));
    await loadHistory(languageCode: languageCode);
  }

  Future<void> selectHistoryDate(
    String? date, {
    required String languageCode,
  }) async {
    final String? normalized = _normalizedFilter(date);
    if (normalized == state.selectedHistoryDate &&
        state.selectedHistoryMonth == null &&
        state.historyFromDate == null &&
        state.historyToDate == null) {
      return;
    }
    emit(
      state.copyWith(
        selectedHistoryDate: normalized,
        clearSelectedHistoryDate: normalized == null,
        clearSelectedHistoryMonth: true,
        clearHistoryFromDate: true,
        clearHistoryToDate: true,
      ),
    );
    await loadHistory(languageCode: languageCode);
  }

  Future<void> selectHistoryRange({
    String? from,
    String? to,
    required String languageCode,
  }) async {
    final String? normalizedFrom = _normalizedFilter(from);
    final String? normalizedTo = _normalizedFilter(to);
    if (normalizedFrom == state.historyFromDate &&
        normalizedTo == state.historyToDate &&
        state.selectedHistoryMonth == null &&
        state.selectedHistoryDate == null) {
      return;
    }
    emit(
      state.copyWith(
        historyFromDate: normalizedFrom,
        clearHistoryFromDate: normalizedFrom == null,
        historyToDate: normalizedTo,
        clearHistoryToDate: normalizedTo == null,
        clearSelectedHistoryMonth: true,
        clearSelectedHistoryDate: true,
      ),
    );
    await loadHistory(languageCode: languageCode);
  }

  Future<void> clearHistoryFilters({required String languageCode}) async {
    emit(
      state.copyWith(
        selectedHistoryStatus: 'all',
        clearSelectedHistoryMonth: true,
        clearSelectedHistoryDate: true,
        clearHistoryFromDate: true,
        clearHistoryToDate: true,
      ),
    );
    await loadHistory(languageCode: languageCode);
  }

  @override
  Future<void> close() {
    _durationTimer?.cancel();
    return super.close();
  }

  String? _normalizedFilter(String? value) {
    if (value == null || value.trim().isEmpty || value == 'all') return null;
    return value.trim();
  }
}
