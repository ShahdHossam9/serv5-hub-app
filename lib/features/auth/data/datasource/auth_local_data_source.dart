import '../../domain/entities/auth_result.dart';

abstract class AuthLocalDataSource {
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  });

  Future<void> requestPasswordReset(String identifier);

  Future<void> resetPassword({
    required String password,
    required String confirmation,
  });
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  @override
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const AuthResult();
  }

  @override
  Future<void> requestPasswordReset(String identifier) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> resetPassword({
    required String password,
    required String confirmation,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }
}
