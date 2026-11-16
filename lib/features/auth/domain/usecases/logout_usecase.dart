import '../repo/auth_repo.dart';

class LogoutUseCase {
  const LogoutUseCase(this._repo);

  final AuthRepo _repo;

  Future<void> call() => _repo.logout();
}
