import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_entity.dart';

abstract class CheckInRepository {
  Future<Either<Failure, AttendanceEntity>> checkIn();
  Future<Either<Failure, AttendanceEntity>> checkOut();
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance(DateTime date);
}
