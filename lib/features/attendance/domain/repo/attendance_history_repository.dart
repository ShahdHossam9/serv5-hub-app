import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_history_entity.dart';

abstract class AttendanceHistoryRepository {
  Future<Either<Failure, AttendanceHistoryPageEntity>> getHistory({
    String? month,
    String? from,
    String? to,
    String? status,
    required String languageCode,
  });
}
