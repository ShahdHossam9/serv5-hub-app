import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/requests_entity.dart';
import '../repo/requests_repository.dart';

class CreatePermissionRequestUseCase {
  const CreatePermissionRequestUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, RequestSubmissionEntity>> call(
    CreatePermissionRequestEntity request, {
    required String languageCode,
  }) {
    return _repository.createPermissionRequest(
      request,
      languageCode: languageCode,
    );
  }
}
