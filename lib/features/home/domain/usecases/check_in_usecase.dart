import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/use_case/use_case.dart';
import '../entities/attendance_entity.dart';
import '../repo/check_in_repository.dart';

class CheckInUseCase extends UseCase<AttendanceEntity> {
  CheckInUseCase(this._repository);

  final CheckInRepository _repository;

  @override
  Future<Either<Failure, AttendanceEntity>> call() {
    return _repository.checkIn();
  }
}
