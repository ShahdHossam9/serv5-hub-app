import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/attendance_device_failure.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repo/check_in_repository.dart';
import '../datasource/attendance_device_service.dart';
import '../datasource/check_in_remote_data_source.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  const CheckInRepositoryImpl(this._remoteDataSource);

  final CheckInRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AttendanceEntity>> checkIn() async {
    try {
      return Right<Failure, AttendanceEntity>(
        await _remoteDataSource.checkIn(),
      );
    } on AttendanceDeviceServiceException catch (exception) {
      return Left<Failure, AttendanceEntity>(
        AttendanceDeviceFailure(exception.issue),
      );
    } on Failure catch (failure) {
      return Left<Failure, AttendanceEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, AttendanceEntity>(
        ServerFailure('Invalid attendance response: ${exception.message}'),
      );
    } on TypeError catch (error) {
      return Left<Failure, AttendanceEntity>(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity>> checkOut() async {
    try {
      return Right<Failure, AttendanceEntity>(
        await _remoteDataSource.checkOut(),
      );
    } on AttendanceDeviceServiceException catch (exception) {
      return Left<Failure, AttendanceEntity>(
        AttendanceDeviceFailure(exception.issue),
      );
    } on Failure catch (failure) {
      return Left<Failure, AttendanceEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, AttendanceEntity>(
        ServerFailure('Invalid attendance response: ${exception.message}'),
      );
    } on TypeError catch (error) {
      return Left<Failure, AttendanceEntity>(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance(
    DateTime date,
  ) async {
    try {
      return Right<Failure, AttendanceEntity?>(
        await _remoteDataSource.getTodayAttendance(date),
      );
    } on Failure catch (failure) {
      return Left<Failure, AttendanceEntity?>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, AttendanceEntity?>(
        ServerFailure(
          'Invalid attendance summary response: ${exception.message}',
        ),
      );
    } on TypeError catch (error) {
      return Left<Failure, AttendanceEntity?>(ServerFailure(error.toString()));
    }
  }
}
