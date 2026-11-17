import 'package:dio/dio.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/network/api_end_points.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/attendance_history_entity.dart';
import '../models/attendance_history_model.dart';

abstract class AttendanceHistoryRemoteDataSource {
  Future<AttendanceHistoryPageEntity> getHistory({
    String? month,
    int? year,
    String? fromDate,
    String? toDate,
    String? from,
    String? to,
    String? date,
    String? status,
    required String languageCode,
  });
}

class AttendanceHistoryRemoteDataSourceImpl
    implements AttendanceHistoryRemoteDataSource {
  const AttendanceHistoryRemoteDataSourceImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<AttendanceHistoryPageEntity> getHistory({
    String? month,
    int? year,
    String? fromDate,
    String? toDate,
    String? from,
    String? to,
    String? date,
    String? status,
    required String languageCode,
  }) async {
    final Map<String, dynamic> queryParameters = <String, dynamic>{
      if (month != null && month.isNotEmpty) 'month': month,
      'year': ?year,
      if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
      if (from != null && from.isNotEmpty) 'from': from,
      if (to != null && to.isNotEmpty) 'to': to,
      if (date != null && date.isNotEmpty) 'date': date,
      if (status != null && status.isNotEmpty && status != 'all')
        'status': status,
    };

    final result = await _apiService.get(
      urlEndPoint: ApisEndpoints.attendanceHistory,
      queryParameters: queryParameters,
      options: Options(
        headers: <String, String>{'Accept-Language': languageCode},
      ),
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is! Map) {
        throw const ServerFailure('Invalid attendance history response.');
      }

      final Map<String, dynamic> json = Map<String, dynamic>.from(response);
      if (json['success'] == false || json['status'] == false) {
        throw ServerFailure(
          _responseMessage(json) ?? 'Unable to load attendance history.',
        );
      }
      if (json['data'] is! Map &&
          (json['data'] is! Map || (json['data'] as Map)['data'] is! Map)) {
        throw const ServerFailure('Invalid attendance history response.');
      }

      return AttendanceHistoryModel.fromJson(json).toEntity();
    });
  }
}

String? _responseMessage(Map<String, dynamic> json) {
  final dynamic message = json['message'];
  if (message is String && message.trim().isNotEmpty) return message;
  return null;
}
