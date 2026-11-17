import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/requests_entity.dart';
import '../repo/requests_repository.dart';

class GetRequestsUseCase {
  const GetRequestsUseCase(this._repository);

  final RequestsRepository _repository;

  Future<Either<Failure, RequestsPageEntity>> call({
    String? status,
    String? requestType,
    int page = 1,
    required String languageCode,
  }) {
    return _repository.getRequests(
      status: status,
      requestType: requestType,
      page: page,
      languageCode: languageCode,
    );
  }
}
