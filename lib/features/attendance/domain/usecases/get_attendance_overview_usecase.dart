import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_overview_entity.dart';
import '../repo/attendance_overview_repository.dart';

class GetAttendanceOverviewUseCase {
  const GetAttendanceOverviewUseCase(this._repository);
  final AttendanceOverviewRepository _repository;

  Future<Either<Failure, AttendanceOverviewEntity>> call({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  }) => _repository.getOverview(
    fromDate: fromDate,
    toDate: toDate,
    status: status,
    employeeId: employeeId,
    branchId: branchId,
    page: page,
    perPage: perPage,
    languageCode: languageCode,
  );
}
