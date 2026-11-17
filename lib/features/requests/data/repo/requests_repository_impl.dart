import 'package:dartz/dartz.dart';

import '../../../../core/failure/failures.dart';
import '../../domain/entities/requests_entity.dart';
import '../../domain/repo/requests_repository.dart';
import '../datasource/requests_remote_data_source.dart';

class RequestsRepositoryImpl implements RequestsRepository {
  const RequestsRepositoryImpl(this._remoteDataSource);

  final RequestsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, RequestsPageEntity>> getRequests({
    String? status,
    String? requestType,
    required int page,
    required String languageCode,
  }) async {
    try {
      return Right<Failure, RequestsPageEntity>(
        await _remoteDataSource.getRequests(
          status: status,
          requestType: requestType,
          page: page,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, RequestsPageEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, RequestsPageEntity>(
        ServerFailure('Invalid leave requests response: ${exception.message}'),
      );
    } on TypeError catch (error) {
      return Left<Failure, RequestsPageEntity>(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, RequestSubmissionEntity>> createLeaveRequest(
    CreateLeaveRequestEntity request, {
    required String languageCode,
  }) async {
    try {
      return Right<Failure, RequestSubmissionEntity>(
        await _remoteDataSource.createLeaveRequest(
          request,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, RequestSubmissionEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, RequestSubmissionEntity>(
        ServerFailure('Invalid leave request response: ${exception.message}'),
      );
    } on TypeError catch (error) {
      return Left<Failure, RequestSubmissionEntity>(
        ServerFailure(error.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, RequestSubmissionEntity>> createPermissionRequest(
    CreatePermissionRequestEntity request, {
    required String languageCode,
  }) async {
    try {
      return Right<Failure, RequestSubmissionEntity>(
        await _remoteDataSource.createPermissionRequest(
          request,
          languageCode: languageCode,
        ),
      );
    } on Failure catch (failure) {
      return Left<Failure, RequestSubmissionEntity>(failure);
    } on FormatException catch (exception) {
      return Left<Failure, RequestSubmissionEntity>(
        ServerFailure('Invalid leave request response: ${exception.message}'),
      );
    } on TypeError catch (error) {
      return Left<Failure, RequestSubmissionEntity>(
        ServerFailure(error.toString()),
      );
    }
  }
}
