class HomeState {
  const HomeState({
    this.isCheckedIn = false,
    this.checkInTime,
    this.checkOutTime,
    this.workingDuration = Duration.zero,
    this.selectedNavigationIndex = 0,
  });

  final bool isCheckedIn;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Duration workingDuration;
  final int selectedNavigationIndex;

  HomeState copyWith({
    bool? isCheckedIn,
    DateTime? checkInTime,
    bool clearCheckInTime = false,
    DateTime? checkOutTime,
    bool clearCheckOutTime = false,
    Duration? workingDuration,
    int? selectedNavigationIndex,
  }) {
    return HomeState(
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      checkInTime: clearCheckInTime ? null : checkInTime ?? this.checkInTime,
      checkOutTime: clearCheckOutTime
          ? null
          : checkOutTime ?? this.checkOutTime,
      workingDuration: workingDuration ?? this.workingDuration,
      selectedNavigationIndex:
          selectedNavigationIndex ?? this.selectedNavigationIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeState &&
          isCheckedIn == other.isCheckedIn &&
          checkInTime == other.checkInTime &&
          checkOutTime == other.checkOutTime &&
          workingDuration == other.workingDuration &&
          selectedNavigationIndex == other.selectedNavigationIndex;

  @override
  int get hashCode => Object.hash(
    isCheckedIn,
    checkInTime,
    checkOutTime,
    workingDuration,
    selectedNavigationIndex,
  );
}
