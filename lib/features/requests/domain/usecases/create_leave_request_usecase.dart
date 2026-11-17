import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/requests_entity.dart';
import '../repo/requests_repository.dart';

class CreateLeaveRequestUseCase {
  const CreateLeaveRequestUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, RequestSubmissionEntity>> call(
    CreateLeaveRequestEntity request, {
    required String languageCode,
  }) {
    return _repository.createLeaveRequest(request, languageCode: languageCode);
  }
}
