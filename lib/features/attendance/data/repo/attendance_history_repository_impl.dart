import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/attendance_history_entity.dart';
import '../../domain/repo/attendance_history_repository.dart';
import '../datasource/attendance_history_remote_data_source.dart';

class AttendanceHistoryRepositoryImpl implements AttendanceHistoryRepository {
  const AttendanceHistoryRepositoryImpl(this._remoteDataSource);

  final AttendanceHistoryRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AttendanceHistoryPageEntity>> getHistory({
    String? month,
    int? year,
    String? fromDate,
    String? toDate,
    String? from,
    String? to,
    String? date,
    String? status,
    required String languageCode,
  }) async {
    try {
      return Right<Failure, AttendanceHistoryPageEntity>(
        await _remoteDataSource.getHistory(
          month: month,
          year: year,
          fromDate: fromDate,
          toDate: toDate,
          from: from,
          to: to,
          date: date,
          status: status,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, AttendanceHistoryPageEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, AttendanceHistoryPageEntity>(
        ServerFailure(
          'Invalid attendance history response: ${exception.message}',
        ),
      );
    } on TypeError catch (error) {
      return Left<Failure, AttendanceHistoryPageEntity>(
        ServerFailure(error.toString()),
      );
    }
  }
}
