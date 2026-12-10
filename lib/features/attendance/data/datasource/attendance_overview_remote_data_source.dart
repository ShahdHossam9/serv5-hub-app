import 'package:dio/dio.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/network/api_end_points.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/attendance_overview_entity.dart';
import '../models/attendance_overview_model.dart';

abstract interface class AttendanceOverviewRemoteDataSource {
  Future<AttendanceOverviewEntity> getOverview({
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

class AttendanceOverviewRemoteDataSourceImpl
    implements AttendanceOverviewRemoteDataSource {
  const AttendanceOverviewRemoteDataSourceImpl(this._apiService);
  final ApiService _apiService;

  @override
  Future<AttendanceOverviewEntity> getOverview({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  }) async {
    final Map<String, dynamic> query = <String, dynamic>{
      if (employeeId case final int id) 'employee_id': id,
      'from_date': fromDate,
      'to_date': toDate,
      'status': status,
      if (employeeId == null) 'page': page,
      if (employeeId == null) 'per_page': perPage,
      if (branchId case final int id) 'branch_id': id,
    };
    for (var attempt = 0; attempt < 2; attempt++) {
      final result = await _apiService.get(
        urlEndPoint: ApisEndpoints.attendanceOverview,
        queryParameters: query,
        options: Options(
          headers: <String, String>{'Accept-Language': languageCode},
        ),
      );
      final Object? response = result.fold<Object?>(
        (Failure failure) => failure,
        (dynamic value) => value,
      );
      if (response is Failure) {
        if (response.statusCode == 500 && attempt == 0) continue;
        throw response;
      }
      if (response is! Map) {
        throw const ServerFailure('Invalid attendance overview response.');
      }
      final Map<String, dynamic> json = Map<String, dynamic>.from(response);
      if (json['success'] == false) {
        throw ServerFailure(
          _message(json) ?? 'Unable to load attendance overview.',
        );
      }
      if (json['data'] is! List) {
        throw const ServerFailure('Invalid attendance overview response.');
      }
      return AttendanceOverviewModel.fromJson(json).toEntity();
    }
    throw const ServerFailure(
      'Unable to load attendance overview.',
      statusCode: 500,
    );
  }
}

String? _message(Map<String, dynamic> json) {
  final dynamic value = json['message'];
  return value is String && value.trim().isNotEmpty ? value : null;
}
