import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';

import '../../domain/entities/current_user.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/request_password_reset_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._signInUseCase,
    required this._getCurrentUserUseCase,
    required this._logoutUseCase,
    required AuthSessionManager sessionManager,
    required this._requestPasswordResetUseCase,
    required this._resetPasswordUseCase,
  }) : super(const AuthInitial()) {
    _sessionManager = sessionManager;
  }

  final SignInUseCase _signInUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LogoutUseCase _logoutUseCase;
  late final AuthSessionManager _sessionManager;
  bool _isLoggingOut = false;
  final RequestPasswordResetUseCase _requestPasswordResetUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;

  Future<bool> signIn({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    emit(const AuthSubmitting());
    try {
      final result = await _signInUseCase(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
      );
      if (!result.isAuthenticated) {
        emit(
          const AuthSignInFailure(
            'Your email, employee ID, or password may be incorrect.',
          ),
        );
        return false;
      }
      emit(const AuthInitial());
      return true;
    } on Failure catch (failure) {
      emit(AuthSignInFailure(failure.errorMessage));
      return false;
    } catch (error) {
      emit(AuthSignInFailure(error.toString()));
      return false;
    }
  }

  Future<CurrentUser?> fetchCurrentUser() async {
    emit(const AuthUserLoading());
    try {
      final CurrentUser user = await _getCurrentUserUseCase();
      emit(AuthUserLoaded(user));
      return user;
    } on Failure catch (failure) {
      emit(AuthUserFailure(failure.errorMessage));
      return null;
    } catch (error) {
      emit(AuthUserFailure(error.toString()));
      return null;
    }
  }

  Future<bool> logout() async {
    if (_isLoggingOut) return false;
    _isLoggingOut = true;
    emit(const AuthLoggingOut());
    try {
      await _logoutUseCase();
      await _clearSession();
      emit(const AuthLoggedOut());
      return true;
    } on Failure catch (failure) {
      emit(AuthLogoutFailure(failure.errorMessage));
      return false;
    } catch (error) {
      emit(AuthLogoutFailure(error.toString()));
      return false;
    } finally {
      _isLoggingOut = false;
    }
  }

  Future<void> _clearSession() async {
    await _sessionManager.clearSession();
  }

  Future<bool> requestPasswordReset(String identifier) async {
    emit(const AuthSubmitting());
    try {
      await _requestPasswordResetUseCase(identifier);
      emit(const AuthPasswordResetRequested());
      return true;
    } on Failure catch (failure) {
      emit(AuthFailure(failure.errorMessage));
      return false;
    } catch (error) {
      emit(AuthFailure(error.toString()));
      return false;
    }
  }

  Future<bool> resetPassword({
    required String password,
    required String confirmation,
  }) async {
    emit(const AuthSubmitting());
    try {
      await _resetPasswordUseCase(
        password: password,
        confirmation: confirmation,
      );
      emit(const AuthPasswordReset());
      return true;
    } on Failure catch (failure) {
      emit(AuthFailure(failure.errorMessage));
      return false;
    } catch (error) {
      emit(AuthFailure(error.toString()));
      return false;
    }
  }
}
