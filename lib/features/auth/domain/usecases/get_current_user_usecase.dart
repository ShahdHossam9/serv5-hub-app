import '../entities/current_user.dart';
import '../repo/auth_repo.dart';

class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repo);

  final AuthRepo _repo;

  Future<CurrentUser> call() => _repo.getCurrentUser();
}
