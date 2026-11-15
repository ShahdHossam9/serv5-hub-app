import 'package:dio/dio.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/core/network/api_end_points.dart';
import 'package:serv5_hub/core/network/api_service.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';

import '../../domain/entities/auth_result.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiService, this._sessionManager);

  final ApiService _apiService;
  final AuthSessionManager _sessionManager;

  @override
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
  }) async {
    final result = await _apiService.post(
      urlEndPoint: ApisEndpoints.login,
      data: <String, dynamic>{'email': identifier, 'password': password},
      options: Options(
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        extra: <String, dynamic>{ApiService.skipAuthExtraKey: true},
      ),
    );

    return result.fold((Failure failure) => throw failure, (
      dynamic response,
    ) async {
      if (response is! Map<String, dynamic>) {
        throw const ServerFailure('Invalid login response.');
      }

      final AuthResult authResult = AuthResult.fromJson(response);
      if (!authResult.isAuthenticated || authResult.accessToken == null) {
        throw ServerFailure(
          response['message']?.toString() ??
              'Your email or password may be incorrect.',
        );
      }

      await _sessionManager.persistAuthenticatedSession(
        accessToken: authResult.accessToken!,
        refreshToken: authResult.refreshToken,
        accessExpiresAt: TokenStorageService.resolveUtcExpiryIso(
          expiresAt: authResult.accessExpiresAt,
          expiresInSeconds: authResult.expiresInSeconds,
        ),
        refreshExpiresAt: authResult.refreshExpiresAt,
        userRole: authResult.employee?['role']?.toString(),
        userJson: authResult.employee,
      );
      return authResult;
    });
  }
}
