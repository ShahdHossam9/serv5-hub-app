import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/absence_entity.dart';
import '../repo/absences_repository.dart';

class GetAbsencesUseCase {
  const GetAbsencesUseCase(this._repository);

  final AbsencesRepository _repository;

  Future<Either<Failure, AbsencePageEntity>> call({
    required String date,
    required int branchId,
    required int page,
    required int perPage,
    required String languageCode,
  }) => _repository.getAbsences(
    date: date,
    branchId: branchId,
    page: page,
    perPage: perPage,
    languageCode: languageCode,
  );
}
