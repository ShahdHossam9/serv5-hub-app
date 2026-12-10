import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/absence_entity.dart';
import '../../domain/repo/absences_repository.dart';
import '../datasource/absences_remote_data_source.dart';

class AbsencesRepositoryImpl implements AbsencesRepository {
  const AbsencesRepositoryImpl(this._remoteDataSource);

  final AbsencesRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AbsencePageEntity>> getAbsences({
    required String date,
    required int branchId,
    required int page,
    required int perPage,
    required String languageCode,
  }) async {
    try {
      return Right<Failure, AbsencePageEntity>(
        await _remoteDataSource.getAbsences(
          date: date,
          branchId: branchId,
          page: page,
          perPage: perPage,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, AbsencePageEntity>(failure);
    } on Exception catch (exception) {
      return Left<Failure, AbsencePageEntity>(
        ServerFailure(exception.toString()),
      );
    }
  }
}
