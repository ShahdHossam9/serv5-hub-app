import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_overview_entity.dart';

abstract interface class AttendanceOverviewRepository {
  Future<Either<Failure, AttendanceOverviewEntity>> getOverview({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  });
}
