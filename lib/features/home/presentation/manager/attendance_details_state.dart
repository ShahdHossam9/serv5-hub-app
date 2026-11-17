import '../../domain/entities/attendance_history_entity.dart';

class AttendanceDetailsState {
  const AttendanceDetailsState({
    this.isCheckedIn = false,
    this.checkInTime,
    this.checkOutTime,
    this.workingDuration = Duration.zero,
    this.selectedNavigationIndex = 0,
    this.showHistory = false,
    this.historyPage,
    this.isHistoryLoading = false,
    this.historyErrorMessage,
    this.hasLoadedHistory = false,
    this.selectedHistoryMonth,
    this.selectedHistoryStatus = 'all',
    this.selectedHistoryDate,
    this.historyFromDate,
    this.historyToDate,
  });

  final bool isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Duration workingDuration;
  final int selectedNavigationIndex;
  final bool showHistory;
  final AttendanceHistoryPageEntity? historyPage;
  final bool isHistoryLoading;
  final String? historyErrorMessage;
  final bool hasLoadedHistory;
  final String? selectedHistoryMonth;
  final String selectedHistoryStatus;
  final String? selectedHistoryDate;
  final String? historyFromDate;
  final String? historyToDate;

  AttendanceDetailsState copyWith({
    Duration? workingDuration,
    int? selectedNavigationIndex,
    bool? showHistory,
    AttendanceHistoryPageEntity? historyPage,
    bool clearHistoryPage = false,
    bool? isHistoryLoading,
    String? historyErrorMessage,
    bool clearHistoryErrorMessage = false,
    bool? hasLoadedHistory,
    String? selectedHistoryMonth,
    bool clearSelectedHistoryMonth = false,
    String? selectedHistoryStatus,
    String? selectedHistoryDate,
    bool clearSelectedHistoryDate = false,
    String? historyFromDate,
    bool clearHistoryFromDate = false,
    String? historyToDate,
    bool clearHistoryToDate = false,
  }) {
    return AttendanceDetailsState(
      isCheckedIn: isCheckedIn,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime,
      workingDuration: workingDuration ?? this.workingDuration,
      selectedNavigationIndex:
          selectedNavigationIndex ?? this.selectedNavigationIndex,
      showHistory: showHistory ?? this.showHistory,
      historyPage: clearHistoryPage ? null : historyPage ?? this.historyPage,
      isHistoryLoading: isHistoryLoading ?? this.isHistoryLoading,
      historyErrorMessage: clearHistoryErrorMessage
          ? null
          : historyErrorMessage ?? this.historyErrorMessage,
      hasLoadedHistory: hasLoadedHistory ?? this.hasLoadedHistory,
      selectedHistoryMonth: clearSelectedHistoryMonth
          ? null
          : selectedHistoryMonth ?? this.selectedHistoryMonth,
      selectedHistoryStatus:
          selectedHistoryStatus ?? this.selectedHistoryStatus,
      selectedHistoryDate: clearSelectedHistoryDate
          ? null
          : selectedHistoryDate ?? this.selectedHistoryDate,
      historyFromDate: clearHistoryFromDate
          ? null
          : historyFromDate ?? this.historyFromDate,
      historyToDate: clearHistoryToDate
          ? null
          : historyToDate ?? this.historyToDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceDetailsState &&
          isCheckedIn == other.isCheckedIn &&
          checkInTime == other.checkInTime &&
          checkOutTime == other.checkOutTime &&
          workingDuration == other.workingDuration &&
          selectedNavigationIndex == other.selectedNavigationIndex &&
          showHistory == other.showHistory &&
          historyPage == other.historyPage &&
          isHistoryLoading == other.isHistoryLoading &&
          historyErrorMessage == other.historyErrorMessage &&
          hasLoadedHistory == other.hasLoadedHistory &&
          selectedHistoryMonth == other.selectedHistoryMonth &&
          selectedHistoryStatus == other.selectedHistoryStatus &&
          selectedHistoryDate == other.selectedHistoryDate &&
          historyFromDate == other.historyFromDate &&
          historyToDate == other.historyToDate;

  @override
  int get hashCode => Object.hash(
    isCheckedIn,
    checkInTime,
    checkOutTime,
    workingDuration,
    selectedNavigationIndex,
    showHistory,
    historyPage,
    isHistoryLoading,
    historyErrorMessage,
    hasLoadedHistory,
    selectedHistoryMonth,
    selectedHistoryStatus,
    selectedHistoryDate,
    historyFromDate,
    historyToDate,
  );
}
