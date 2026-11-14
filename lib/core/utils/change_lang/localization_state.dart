part of 'localization_cubit.dart';

abstract class LocalizationState {}

final class LocalizationInitial extends LocalizationState {}

final class LocalizationLoading extends LocalizationState {}

final class LocalizationSuccess extends LocalizationState {
  LocalizationSuccess(this.locale);
  final Locale locale;
}

final class LocalizationFailure extends LocalizationState {
  LocalizationFailure(this.errorMessage);
  final String errorMessage;
}
