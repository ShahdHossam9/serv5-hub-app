import '../../domain/entities/absence_entity.dart';

class AbsencesState {
  const AbsencesState({
    this.date,
    this.branchId = 1,
    this.absences = const <AbsenceEntity>[],
    this.totalAbsences = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.isUnauthorized = false,
    this.isForbidden = false,
  });

  final DateTime? date;
  final int branchId;
  final List<AbsenceEntity> absences;
  final int totalAbsences;
  final int currentPage;
  final int lastPage;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final bool isUnauthorized;
  final bool isForbidden;

  bool get hasMore => currentPage < lastPage;

  AbsencesState copyWith({
    DateTime? date,
    int? branchId,
    List<AbsenceEntity>? absences,
    int? totalAbsences,
    int? currentPage,
    int? lastPage,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool? isUnauthorized,
    bool? isForbidden,
    bool clearError = false,
  }) => AbsencesState(
    date: date ?? this.date,
    branchId: branchId ?? this.branchId,
    absences: absences ?? this.absences,
    totalAbsences: totalAbsences ?? this.totalAbsences,
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    isUnauthorized: isUnauthorized ?? this.isUnauthorized,
    isForbidden: isForbidden ?? this.isForbidden,
  );
}
