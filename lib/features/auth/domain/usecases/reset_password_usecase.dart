import '../repo/auth_repo.dart';

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repo);

  final AuthRepo _repo;

  Future<void> call({required String password, required String confirmation}) {
    return _repo.resetPassword(password: password, confirmation: confirmation);
  }
}
