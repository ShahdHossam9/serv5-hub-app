import 'package:get_it/get_it.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';

import '../../features/auth/data/datasource/auth_local_data_source.dart';
import '../../features/auth/data/datasource/auth_remote_data_source.dart';
import '../../features/auth/data/repo/auth_repo_impl.dart';
import '../../features/auth/domain/repo/auth_repo.dart';
import '../../features/auth/domain/usecases/request_password_reset_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/manager/auth_cubit.dart';
import '../../features/home/presentation/manager/attendance_details_cubit.dart';
import '../../features/home/presentation/manager/attendance_details_state.dart';
import '../../features/home/presentation/manager/home_cubit.dart';

final getIt = GetIt.instance;

void registerAuthDependencies() {
  if (!getIt.isRegistered<AuthRemoteDataSource>()) {
    getIt.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt(), getIt()),
    );
  }
  if (!getIt.isRegistered<AuthLocalDataSource>()) {
    getIt.registerLazySingleton<AuthLocalDataSource>(
      AuthLocalDataSourceImpl.new,
    );
  }
  if (!getIt.isRegistered<AuthRepo>()) {
    getIt.registerLazySingleton<AuthRepo>(
      () => AuthRepoImpl(
        getIt<AuthLocalDataSource>(),
        getIt<AuthRemoteDataSource>(),
      ),
    );
  }
  if (!getIt.isRegistered<SignInUseCase>()) {
    getIt.registerLazySingleton<SignInUseCase>(
      () => SignInUseCase(getIt<AuthRepo>()),
    );
  }
  if (!getIt.isRegistered<GetCurrentUserUseCase>()) {
    getIt.registerLazySingleton<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(getIt<AuthRepo>()),
    );
  }
  if (!getIt.isRegistered<LogoutUseCase>()) {
    getIt.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(getIt<AuthRepo>()),
    );
  }
  if (!getIt.isRegistered<RequestPasswordResetUseCase>()) {
    getIt.registerLazySingleton<RequestPasswordResetUseCase>(
      () => RequestPasswordResetUseCase(getIt<AuthRepo>()),
    );
  }
  if (!getIt.isRegistered<ResetPasswordUseCase>()) {
    getIt.registerLazySingleton<ResetPasswordUseCase>(
      () => ResetPasswordUseCase(getIt<AuthRepo>()),
    );
  }
  if (!getIt.isRegistered<AuthCubit>()) {
    getIt.registerFactory<AuthCubit>(
      () => AuthCubit(
        signInUseCase: getIt<SignInUseCase>(),
        getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
        logoutUseCase: getIt<LogoutUseCase>(),
        sessionManager: getIt<AuthSessionManager>(),
        requestPasswordResetUseCase: getIt<RequestPasswordResetUseCase>(),
        resetPasswordUseCase: getIt<ResetPasswordUseCase>(),
      ),
    );
  }
}

void ensureHomeDependencies() {
  if (!getIt.isRegistered<HomeCubit>()) {
    getIt.registerFactory<HomeCubit>(() => HomeCubit());
  }
  if (!getIt.isRegistered<AttendanceDetailsCubit>()) {
    getIt.registerFactoryParam<
      AttendanceDetailsCubit,
      AttendanceDetailsState,
      void
    >(
      (AttendanceDetailsState initialState, _) =>
          AttendanceDetailsCubit(initialState: initialState),
    );
  }
}
