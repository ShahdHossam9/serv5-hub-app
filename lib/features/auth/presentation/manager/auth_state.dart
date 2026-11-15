sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}

final class AuthSignInFailure extends AuthFailure {
  const AuthSignInFailure(super.message);
}

final class AuthPasswordResetRequested extends AuthState {
  const AuthPasswordResetRequested();
}

final class AuthPasswordReset extends AuthState {
  const AuthPasswordReset();
}
