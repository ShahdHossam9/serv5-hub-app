import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_entity.dart';
import '../repo/check_in_repository.dart';

class GetTodayAttendanceUseCase {
  const GetTodayAttendanceUseCase(this._repository);

  final CheckInRepository _repository;

  Future<Either<Failure, AttendanceEntity?>> call(DateTime date) {
    return _repository.getTodayAttendance(date);
  }
}
