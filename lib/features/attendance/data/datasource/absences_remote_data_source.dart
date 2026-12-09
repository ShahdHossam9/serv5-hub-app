import 'package:dio/dio.dart';

import '../../../../core/failure/failures.dart';
import '../../../../core/network/api_end_points.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/absence_entity.dart';
import '../models/absence_page_model.dart';

abstract interface class AbsencesRemoteDataSource {
  Future<AbsencePageEntity> getAbsences({
    required String date,
    required int branchId,
    required int page,
    required int perPage,
    required String languageCode,
  });
}

class AbsencesRemoteDataSourceImpl implements AbsencesRemoteDataSource {
  const AbsencesRemoteDataSourceImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<AbsencePageEntity> getAbsences({
    required String date,
    required int branchId,
    required int page,
    required int perPage,
    required String languageCode,
  }) async {
    final result = await _apiService.get(
      urlEndPoint: ApisEndpoints.attendanceAbsences,
      queryParameters: <String, dynamic>{
        'date': date,
        'branch_id': branchId,
        'page': page,
        'per_page': perPage,
      },
      options: Options(
        headers: <String, String>{'Accept-Language': languageCode},
      ),
    );

    return result.fold((Failure failure) => throw failure, (dynamic response) {
      if (response is! Map) {
        throw const ServerFailure('Invalid absences response.');
      }
      final Map<String, dynamic> json = Map<String, dynamic>.from(response);
      if (json['success'] == false) {
        throw ServerFailure(
          json['message']?.toString() ?? 'Unable to load absences.',
        );
      }
      if (json['data'] is! List) {
        throw const ServerFailure('Invalid absences response.');
      }
      return AbsencePageModel.fromJson(json).toEntity();
    });
  }
}
