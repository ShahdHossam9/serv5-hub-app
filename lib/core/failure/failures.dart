import 'package:dio/dio.dart';

abstract class Failure {
  const Failure(
    this.errorMessage, {
    this.errorCode,
    this.fieldErrors = const {},
  });

  final String errorMessage;
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  int? get statusCode => null;

  bool get isCancelled =>
      this is RequestCancelledFailure || errorCode == 'request_cancelled';
}

bool isRequestCancelledError(Object error) {
  if (error is Failure) {
    return error.isCancelled;
  }
  if (error is DioException) {
    return error.type == DioExceptionType.cancel ||
        CancelToken.isCancel(error);
  }
  return false;
}

class ServerFailure extends Failure {
  const ServerFailure(
    super.errorMessage, {
    this.statusCode,
    super.errorCode,
    super.fieldErrors = const {},
  });

  @override
  final int? statusCode;

  factory ServerFailure.fromDioException(DioException exception) {
    if (exception.type == DioExceptionType.cancel ||
        CancelToken.isCancel(exception)) {
      return const RequestCancelledFailure();
    }

    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.connectionError) {
      return const ServerFailure(
        'No Internet Connection',
        errorCode: 'network_error',
      );
    }

    final int? statusCode = exception.response?.statusCode;
    final dynamic responseData = exception.response?.data;

    if (responseData is Map<String, dynamic>) {
      String? extractedMessage;
      String? extractedCode;
      final Map<String, List<String>> extractedFieldErrors = {};

      final dynamic errorObj = responseData['error'];
      if (errorObj is Map<String, dynamic>) {
        final dynamic code = errorObj['code'];
        if (code is String && code.trim().isNotEmpty) {
          extractedCode = code.trim();
        }

        final dynamic details = errorObj['details'];
        if (details is Map) {
          details.forEach((key, value) {
            if (value is List) {
              final messages = value
                  .whereType<String>()
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              if (messages.isNotEmpty) {
                extractedFieldErrors[key.toString()] = messages;
              }
            } else if (value is String && value.trim().isNotEmpty) {
              extractedFieldErrors[key.toString()] = [value.trim()];
            }
          });
        }

        final dynamic errMessage = errorObj['message'];
        if (errMessage is String && errMessage.trim().isNotEmpty) {
          extractedMessage = errMessage.trim();
        }
      }

      if (extractedFieldErrors.isNotEmpty) {
        final firstFieldMessages = extractedFieldErrors.values.first;
        if (firstFieldMessages.isNotEmpty) {
          extractedMessage = firstFieldMessages.first;
        }
      }

      if (extractedMessage == null || extractedMessage.isEmpty) {
        final dynamic topMessage = responseData['message'];
        if (topMessage is String && topMessage.trim().isNotEmpty) {
          extractedMessage = topMessage.trim();
        }
      }

      if (extractedFieldErrors.isEmpty && responseData['errors'] is Map) {
        final Map errorsMap = responseData['errors'] as Map;
        errorsMap.forEach((key, value) {
          if (value is List) {
            final messages = value
                .whereType<String>()
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();
            if (messages.isNotEmpty) {
              extractedFieldErrors[key.toString()] = messages;
            }
          }
        });
        if (extractedFieldErrors.isNotEmpty) {
          extractedMessage = extractedFieldErrors.values.first.first;
        }
      }

      if (extractedMessage != null && extractedMessage.isNotEmpty) {
        if (statusCode == 401) {
          return UnauthorizedFailure(
            extractedMessage,
            statusCode: 401,
            errorCode: extractedCode,
            fieldErrors: extractedFieldErrors,
          );
        }
        return ServerFailure(
          extractedMessage,
          statusCode: statusCode,
          errorCode: extractedCode,
          fieldErrors: extractedFieldErrors,
        );
      }
    }

    if (statusCode == 401) {
      return UnauthorizedFailure(
        exception.message ?? 'Unauthorized',
        statusCode: 401,
      );
    }

    return ServerFailure(
      exception.message ?? 'Network request failed',
      statusCode: statusCode,
    );
  }
}

class UnauthorizedFailure extends ServerFailure {
  const UnauthorizedFailure(
    super.errorMessage, {
    super.statusCode = 401,
    super.errorCode,
    super.fieldErrors = const {},
  });
}

class RequestCancelledFailure extends ServerFailure {
  const RequestCancelledFailure([
    super.errorMessage = 'Request was cancelled',
  ]) : super(errorCode: 'request_cancelled');
}

class LocalFailure extends Failure {
  const LocalFailure(super.errorMessage);
}

class OfflineFailure extends Failure {
  const OfflineFailure([super.errorMessage = 'No Internet Connection']);
}

class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException([this.message = 'Server Error', this.statusCode]);

  @override
  String toString() => message;
}

class UnauthorizedException extends ServerException {
  const UnauthorizedException([String message = 'Unauthorized'])
    : super(message, 401);
}

class OfflineException implements Exception {
  final String message;
  const OfflineException([this.message = 'No Internet Connection']);

  @override
  String toString() => message;
}
