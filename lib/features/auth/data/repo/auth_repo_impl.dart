import '../../domain/entities/auth_result.dart';
import '../../domain/repo/auth_repo.dart';
import '../datasource/auth_local_data_source.dart';

class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl(this._dataSource);

  final AuthLocalDataSource _dataSource;

  @override
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) {
    return _dataSource.signIn(
      identifier: identifier,
      password: password,
      rememberMe: rememberMe,
    );
  }

  @override
  Future<void> requestPasswordReset(String identifier) {
    return _dataSource.requestPasswordReset(identifier);
  }

  @override
  Future<void> resetPassword({
    required String password,
    required String confirmation,
  }) {
    return _dataSource.resetPassword(
      password: password,
      confirmation: confirmation,
    );
  }
}
