import '../entities/auth_result.dart';
import '../repo/auth_repo.dart';

class SignInUseCase {
  const SignInUseCase(this._repo);

  final AuthRepo _repo;

  Future<AuthResult> call({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) {
    return _repo.signIn(
      identifier: identifier,
      password: password,
      rememberMe: rememberMe,
    );
  }
}
