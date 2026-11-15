import '../repo/auth_repo.dart';

class RequestPasswordResetUseCase {
  const RequestPasswordResetUseCase(this._repo);

  final AuthRepo _repo;

  Future<void> call(String identifier) {
    return _repo.requestPasswordReset(identifier);
  }
}
