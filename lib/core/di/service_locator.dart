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
import '../../features/home/data/datasource/check_in_remote_data_source.dart';
import '../../features/home/data/datasource/attendance_device_service.dart';
import '../../features/home/data/datasource/attendance_history_remote_data_source.dart';
import '../../features/home/data/repo/check_in_repository_impl.dart';
import '../../features/home/data/repo/attendance_history_repository_impl.dart';
import '../../features/home/domain/repo/check_in_repository.dart';
import '../../features/home/domain/repo/attendance_history_repository.dart';
import '../../features/home/domain/usecases/check_in_usecase.dart';
import '../../features/home/domain/usecases/check_out_usecase.dart';
import '../../features/home/domain/usecases/get_attendance_history_usecase.dart';
import '../../features/home/domain/usecases/get_today_attendance_usecase.dart';
import '../../features/home/presentation/manager/check_in_cubit.dart';
import '../../features/home/presentation/manager/attendance_details_cubit.dart';
import '../../features/home/presentation/manager/attendance_details_state.dart';
import '../../features/home/presentation/manager/home_cubit.dart';
import '../../features/requests/data/datasource/requests_remote_data_source.dart';
import '../../features/requests/data/repo/requests_repository_impl.dart';
import '../../features/requests/domain/repo/requests_repository.dart';
import '../../features/requests/domain/usecases/create_leave_request_usecase.dart';
import '../../features/requests/domain/usecases/create_permission_request_usecase.dart';
import '../../features/requests/domain/usecases/get_requests_usecase.dart';
import '../../features/requests/presentation/manager/requests_cubit.dart';
import '../../features/tasks/data/datasource/tasks_local_data_source.dart';
import '../../features/tasks/data/repo/tasks_repository_impl.dart';
import '../../features/tasks/domain/repo/tasks_repository.dart';
import '../../features/tasks/domain/usecases/create_task_usecase.dart';
import '../../features/tasks/domain/usecases/get_tasks_usecase.dart';
import '../../features/tasks/domain/usecases/update_task_usecase.dart';
import '../../features/tasks/presentation/manager/task_details_cubit.dart';
import '../../features/tasks/presentation/manager/tasks_cubit.dart';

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
  if (!getIt.isRegistered<AttendanceDeviceService>()) {
    getIt.registerLazySingleton<AttendanceDeviceService>(
      AttendanceDeviceServiceImpl.new,
    );
  }
  if (!getIt.isRegistered<CheckInRemoteDataSource>()) {
    getIt.registerLazySingleton<CheckInRemoteDataSource>(
      () => CheckInRemoteDataSourceImpl(getIt(), getIt()),
    );
  }
  if (!getIt.isRegistered<CheckInRepository>()) {
    getIt.registerLazySingleton<CheckInRepository>(
      () => CheckInRepositoryImpl(getIt<CheckInRemoteDataSource>()),
    );
  }
  if (!getIt.isRegistered<CheckInUseCase>()) {
    getIt.registerLazySingleton<CheckInUseCase>(
      () => CheckInUseCase(getIt<CheckInRepository>()),
    );
  }
  if (!getIt.isRegistered<CheckOutUseCase>()) {
    getIt.registerLazySingleton<CheckOutUseCase>(
      () => CheckOutUseCase(getIt<CheckInRepository>()),
    );
  }
  if (!getIt.isRegistered<GetTodayAttendanceUseCase>()) {
    getIt.registerLazySingleton<GetTodayAttendanceUseCase>(
      () => GetTodayAttendanceUseCase(getIt<CheckInRepository>()),
    );
  }
  if (!getIt.isRegistered<AttendanceHistoryRemoteDataSource>()) {
    getIt.registerLazySingleton<AttendanceHistoryRemoteDataSource>(
      () => AttendanceHistoryRemoteDataSourceImpl(getIt()),
    );
  }
  if (!getIt.isRegistered<AttendanceHistoryRepository>()) {
    getIt.registerLazySingleton<AttendanceHistoryRepository>(
      () => AttendanceHistoryRepositoryImpl(
        getIt<AttendanceHistoryRemoteDataSource>(),
      ),
    );
  }
  if (!getIt.isRegistered<GetAttendanceHistoryUseCase>()) {
    getIt.registerLazySingleton<GetAttendanceHistoryUseCase>(
      () => GetAttendanceHistoryUseCase(getIt<AttendanceHistoryRepository>()),
    );
  }
  if (!getIt.isRegistered<CheckInCubit>()) {
    getIt.registerFactory<CheckInCubit>(
      () => CheckInCubit(
        getIt<CheckInUseCase>(),
        getIt<CheckOutUseCase>(),
        getIt<GetTodayAttendanceUseCase>(),
      ),
    );
  }
  if (!getIt.isRegistered<HomeCubit>()) {
    getIt.registerFactory<HomeCubit>(() => HomeCubit());
  }
  if (!getIt.isRegistered<AttendanceDetailsCubit>()) {
    getIt.registerFactoryParam<
      AttendanceDetailsCubit,
      AttendanceDetailsState,
      void
    >(
      (AttendanceDetailsState initialState, _) => AttendanceDetailsCubit(
        initialState: initialState,
        getAttendanceHistoryUseCase: getIt<GetAttendanceHistoryUseCase>(),
      ),
    );
  }
}

void ensureRequestsDependencies() {
  if (!getIt.isRegistered<RequestsRemoteDataSource>()) {
    getIt.registerLazySingleton<RequestsRemoteDataSource>(
      () => RequestsRemoteDataSourceImpl(getIt()),
    );
  }
  if (!getIt.isRegistered<RequestsRepository>()) {
    getIt.registerLazySingleton<RequestsRepository>(
      () => RequestsRepositoryImpl(getIt<RequestsRemoteDataSource>()),
    );
  }
  if (!getIt.isRegistered<GetRequestsUseCase>()) {
    getIt.registerLazySingleton<GetRequestsUseCase>(
      () => GetRequestsUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateLeaveRequestUseCase>()) {
    getIt.registerLazySingleton<CreateLeaveRequestUseCase>(
      () => CreateLeaveRequestUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreatePermissionRequestUseCase>()) {
    getIt.registerLazySingleton<CreatePermissionRequestUseCase>(
      () => CreatePermissionRequestUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<RequestsCubit>()) {
    getIt.registerFactory<RequestsCubit>(
      () => RequestsCubit(
        getIt<GetRequestsUseCase>(),
        getIt<CreateLeaveRequestUseCase>(),
        getIt<CreatePermissionRequestUseCase>(),
      ),
    );
  }
}

void ensureRequestsDependencies() {
  if (!getIt.isRegistered<RequestsRemoteDataSource>()) {
    getIt.registerLazySingleton<RequestsRemoteDataSource>(
      () => RequestsRemoteDataSourceImpl(getIt()),
    );
  }
  if (!getIt.isRegistered<RequestsRepository>()) {
    getIt.registerLazySingleton<RequestsRepository>(
      () => RequestsRepositoryImpl(getIt<RequestsRemoteDataSource>()),
    );
  }
  if (!getIt.isRegistered<GetRequestsUseCase>()) {
    getIt.registerLazySingleton<GetRequestsUseCase>(
      () => GetRequestsUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateLeaveRequestUseCase>()) {
    getIt.registerLazySingleton<CreateLeaveRequestUseCase>(
      () => CreateLeaveRequestUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreatePermissionRequestUseCase>()) {
    getIt.registerLazySingleton<CreatePermissionRequestUseCase>(
      () => CreatePermissionRequestUseCase(getIt<RequestsRepository>()),
    );
  }
  if (!getIt.isRegistered<RequestsCubit>()) {
    getIt.registerFactory<RequestsCubit>(
      () => RequestsCubit(
        getIt<GetRequestsUseCase>(),
        getIt<CreateLeaveRequestUseCase>(),
        getIt<CreatePermissionRequestUseCase>(),
      ),
    );
  }
}

void ensureTasksDependencies() {
  if (!getIt.isRegistered<TasksLocalDataSource>()) {
    getIt.registerLazySingleton<TasksLocalDataSource>(
      TasksLocalDataSourceImpl.new,
    );
  }
  if (!getIt.isRegistered<TasksRepository>()) {
    getIt.registerLazySingleton<TasksRepository>(
      () => TasksRepositoryImpl(getIt<TasksLocalDataSource>()),
    );
  }
  if (!getIt.isRegistered<GetTasksUseCase>()) {
    getIt.registerLazySingleton<GetTasksUseCase>(
      () => GetTasksUseCase(getIt<TasksRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateTaskUseCase>()) {
    getIt.registerLazySingleton<CreateTaskUseCase>(
      () => CreateTaskUseCase(getIt<TasksRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateTaskUseCase>()) {
    getIt.registerLazySingleton<UpdateTaskUseCase>(
      () => UpdateTaskUseCase(getIt<TasksRepository>()),
    );
  }
  if (!getIt.isRegistered<TasksCubit>()) {
    getIt.registerFactory<TasksCubit>(
      () => TasksCubit(
        getTasksUseCase: getIt<GetTasksUseCase>(),
        createTaskUseCase: getIt<CreateTaskUseCase>(),
      ),
    );
  }
  if (!getIt.isRegistered<TaskDetailsCubit>()) {
    getIt.registerFactory<TaskDetailsCubit>(
      () => TaskDetailsCubit(
        getTasksUseCase: getIt<GetTasksUseCase>(),
        updateTaskUseCase: getIt<UpdateTaskUseCase>(),
      ),
    );
  }
}
