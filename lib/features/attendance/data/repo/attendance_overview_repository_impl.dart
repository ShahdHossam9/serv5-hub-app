import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/attendance_overview_entity.dart';
import '../../domain/repo/attendance_overview_repository.dart';
import '../datasource/attendance_overview_remote_data_source.dart';

class AttendanceOverviewRepositoryImpl implements AttendanceOverviewRepository {
  const AttendanceOverviewRepositoryImpl(this._remoteDataSource);
  final AttendanceOverviewRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AttendanceOverviewEntity>> getOverview({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  }) async {
    try {
      return Right<Failure, AttendanceOverviewEntity>(
        await _remoteDataSource.getOverview(
          fromDate: fromDate,
          toDate: toDate,
          status: status,
          employeeId: employeeId,
          branchId: branchId,
          page: page,
          perPage: perPage,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, AttendanceOverviewEntity>(failure);
    } on Exception catch (exception) {
      return Left<Failure, AttendanceOverviewEntity>(
        ServerFailure(exception.toString()),
      );
    }
  }
}
