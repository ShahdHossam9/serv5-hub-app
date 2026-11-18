import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../entities/attendance_history_entity.dart';
import '../repo/attendance_history_repository.dart';

class GetAttendanceHistoryUseCase {
  const GetAttendanceHistoryUseCase(this._repository);

  final AttendanceHistoryRepository _repository;

  Future<Either<Failure, AttendanceHistoryPageEntity>> call({
    String? month,
    String? from,
    String? to,
    String? status,
    required String languageCode,
  }) {
    return _repository.getHistory(
      month: month,
      from: from,
      to: to,
      status: status,
      languageCode: languageCode,
    );
  }
}
