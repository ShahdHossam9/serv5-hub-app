enum LegacyWebsiteStatus { initial, loading, loaded, failure }

class LegacyWebsiteState {
  const LegacyWebsiteState({
    this.status = LegacyWebsiteStatus.initial,
    this.progress = 0,
    this.canGoBack = false,
    this.errorMessage,
  });

  final LegacyWebsiteStatus status;
  final int progress;
  final bool canGoBack;
  final String? errorMessage;

  bool get isLoading =>
      status == LegacyWebsiteStatus.initial ||
      status == LegacyWebsiteStatus.loading;

  LegacyWebsiteState copyWith({
    LegacyWebsiteStatus? status,
    int? progress,
    bool? canGoBack,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return LegacyWebsiteState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      canGoBack: canGoBack ?? this.canGoBack,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
