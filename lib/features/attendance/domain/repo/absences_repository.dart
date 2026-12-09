import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/absence_entity.dart';

abstract interface class AbsencesRepository {
  Future<Either<Failure, AbsencePageEntity>> getAbsences({
    required String date,
    required int branchId,
    required int page,
    required int perPage,
    required String languageCode,
  });
}
