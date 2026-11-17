class AttendanceDetailsState {
  const AttendanceDetailsState({
    this.isCheckedIn = false,
    this.checkInTime,
    this.checkOutTime,
    this.workingDuration = Duration.zero,
    this.selectedNavigationIndex = 0,
    this.showHistory = false,
  });

  final bool isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Duration workingDuration;
  final int selectedNavigationIndex;
  final bool showHistory;

  AttendanceDetailsState copyWith({
    Duration? workingDuration,
    int? selectedNavigationIndex,
    bool? showHistory,
  }) {
    return AttendanceDetailsState(
      isCheckedIn: isCheckedIn,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime,
      workingDuration: workingDuration ?? this.workingDuration,
      selectedNavigationIndex:
          selectedNavigationIndex ?? this.selectedNavigationIndex,
      showHistory: showHistory ?? this.showHistory,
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
          showHistory == other.showHistory;

  @override
  int get hashCode => Object.hash(
    isCheckedIn,
    checkInTime,
    checkOutTime,
    workingDuration,
    selectedNavigationIndex,
    showHistory,
  );
}
