import 'package:serv5_hub/core/failure/failures.dart';

import '../../domain/entities/auth_result.dart';
import '../../domain/entities/current_user.dart';
import '../../domain/repo/auth_repo.dart';
import '../datasource/auth_local_data_source.dart';
import '../datasource/auth_remote_data_source.dart';

class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl(this._localDataSource, this._remoteDataSource);

  final AuthLocalDataSource _localDataSource;
  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      return await _remoteDataSource.signIn(
        identifier: identifier,
        password: password,
      );
    } on Failure {
      rethrow;
    } catch (error) {
      throw ServerFailure(error.toString());
    }
  }

  @override
  Future<CurrentUser> getCurrentUser() async {
    try {
      return await _remoteDataSource.getCurrentUser();
    } on Failure {
      rethrow;
    } catch (error) {
      throw ServerFailure(error.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } on Failure {
      rethrow;
    } catch (error) {
      throw ServerFailure(error.toString());
    }
  }

  @override
  Future<void> requestPasswordReset(String identifier) {
    return _localDataSource.requestPasswordReset(identifier);
  }

  @override
  Future<void> resetPassword({
    required String password,
    required String confirmation,
  }) {
    return _localDataSource.resetPassword(
      password: password,
      confirmation: confirmation,
    );
  }
}
