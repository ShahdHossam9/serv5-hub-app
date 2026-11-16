import '../entities/auth_result.dart';
import '../entities/current_user.dart';

abstract class AuthRepo {
  Future<AuthResult> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  });

  Future<CurrentUser> getCurrentUser();

  Future<void> logout();

  Future<void> requestPasswordReset(String identifier);

  Future<void> resetPassword({
    required String password,
    required String confirmation,
  });
}
