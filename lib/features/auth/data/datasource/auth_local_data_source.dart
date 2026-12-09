abstract class AuthLocalDataSource {
  Future<void> requestPasswordReset(String identifier);

  Future<void> resetPassword({
    required String password,
    required String confirmation,
  });
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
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
