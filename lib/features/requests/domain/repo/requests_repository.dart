import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/requests_entity.dart';

abstract class RequestsRepository {
  Future<Either<Failure, RequestsPageEntity>> getRequests({
    String? status,
    String? requestType,
    required int page,
    required String languageCode,
  });

  Future<Either<Failure, RequestSubmissionEntity>> createLeaveRequest(
    CreateLeaveRequestEntity request, {
    required String languageCode,
  });

  Future<Either<Failure, RequestSubmissionEntity>> createPermissionRequest(
    CreatePermissionRequestEntity request, {
    required String languageCode,
  });
}
