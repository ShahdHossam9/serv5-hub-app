import '../../../../core/failure/failures.dart';
import '../../domain/entities/requests_entity.dart';

class RequestsState {
  const RequestsState({
    this.page,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.lastSubmissionSucceeded = false,
    this.selectedStatus = 'all',
    this.selectedRequestType = 'all',
    this.errorMessage,
    this.submissionError,
    this.submissionMessage,
    this.fieldErrors = const <String, List<String>>{},
  });

  final RequestsPageEntity? page;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isSubmitting;
  final bool lastSubmissionSucceeded;
  final String selectedStatus;
  final String selectedRequestType;
  final String? errorMessage;
  final String? submissionError;
  final String? submissionMessage;
  final Map<String, List<String>> fieldErrors;

  bool get isInitialLoading => isLoading && page == null;

  RequestsState copyWith({
    RequestsPageEntity? page,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isSubmitting,
    bool? lastSubmissionSucceeded,
    String? selectedStatus,
    String? selectedRequestType,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? submissionError,
    bool clearSubmissionError = false,
    String? submissionMessage,
    bool clearSubmissionMessage = false,
    Map<String, List<String>>? fieldErrors,
    bool clearFieldErrors = false,
  }) {
    return RequestsState(
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      lastSubmissionSucceeded:
          lastSubmissionSucceeded ?? this.lastSubmissionSucceeded,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedRequestType: selectedRequestType ?? this.selectedRequestType,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      submissionError: clearSubmissionError
          ? null
          : submissionError ?? this.submissionError,
      submissionMessage: clearSubmissionMessage
          ? null
          : submissionMessage ?? this.submissionMessage,
      fieldErrors: clearFieldErrors
          ? const <String, List<String>>{}
          : fieldErrors ?? this.fieldErrors,
    );
  }
}

extension RequestsFailureState on RequestsState {
  RequestsState withSubmissionFailure(Failure failure) => copyWith(
    isSubmitting: false,
    lastSubmissionSucceeded: false,
    submissionError: failure.errorMessage,
    fieldErrors: failure.fieldErrors,
  );
}
