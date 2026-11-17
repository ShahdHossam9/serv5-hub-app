import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_entity.dart';
import 'package:serv5_hub/features/attendance/domain/entities/branch_entity.dart';
import 'package:serv5_hub/features/attendance/domain/repo/check_in_repository.dart';
import 'package:serv5_hub/features/attendance/domain/usecases/check_in_usecase.dart';
import 'package:serv5_hub/features/attendance/domain/usecases/check_out_usecase.dart';
import 'package:serv5_hub/features/attendance/domain/usecases/get_today_attendance_usecase.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/check_in_cubit.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/check_in_state.dart';

void main() {
  group('CheckInCubit', () {
    test('restores today attendance and blocks duplicate check-in', () async {
      final Completer<Either<Failure, AttendanceEntity>> completer =
          Completer<Either<Failure, AttendanceEntity>>();
      final _FakeCheckInRepository repository = _FakeCheckInRepository(
        checkIn: () => completer.future,
      );
      final CheckInCubit cubit = _cubit(repository);
      addTearDown(cubit.close);
      final List<CheckInState> states = <CheckInState>[];
      cubit.stream.listen(states.add);

      await cubit.loadTodayAttendance();
      expect(cubit.state, isA<AttendanceLoaded>());
      expect((cubit.state as AttendanceLoaded).attendance, isNull);

      final Future<void> request = cubit.checkIn();
      expect(cubit.state, isA<CheckInSubmitting>());
      await cubit.checkIn();
      expect(repository.checkInCalls, 1);

      completer.complete(Right<Failure, AttendanceEntity>(_attendance()));
      await request;
      expect(
        states.any((CheckInState state) => state is CheckInSuccess),
        isTrue,
      );
      expect(cubit.state, isA<AttendanceLoaded>());
      expect(repository.todayCalls, 2);

      await cubit.checkIn();
      expect(repository.checkInCalls, 1);
    });

    test('allows one check-out after restored check-in', () async {
      final AttendanceEntity attendance = _attendance();
      final _FakeCheckInRepository repository = _FakeCheckInRepository(
        todayAttendance: attendance,
        checkOut: () async => Right<Failure, AttendanceEntity>(
          AttendanceEntity(
            message: 'Checked out.',
            uuid: attendance.uuid,
            date: attendance.date,
            checkInTime: attendance.checkInTime,
            checkOutTime: DateTime(2026, 11, 15, 17),
            status: attendance.status,
            statusLabel: attendance.statusLabel,
            branch: attendance.branch,
          ),
        ),
      );
      final CheckInCubit cubit = _cubit(repository);
      addTearDown(cubit.close);
      final List<CheckInState> states = <CheckInState>[];
      cubit.stream.listen(states.add);

      await cubit.loadTodayAttendance();
      await cubit.checkOut();
      await Future<void>.delayed(Duration.zero);
      expect(
        states.any(
          (CheckInState state) =>
              state is CheckInSuccess &&
              state.action == AttendanceAction.checkOut,
        ),
        isTrue,
      );
      expect(cubit.state, isA<AttendanceLoaded>());
      expect(repository.todayCalls, 2);

      await cubit.checkOut();
      expect(repository.checkOutCalls, 1);
    });

    test('surfaces the mapped server failure', () async {
      final _FakeCheckInRepository repository = _FakeCheckInRepository(
        checkIn: () async => const Left<Failure, AttendanceEntity>(
          ServerFailure('Unauthorized', statusCode: 401),
        ),
      );
      final CheckInCubit cubit = _cubit(repository);
      addTearDown(cubit.close);

      await cubit.loadTodayAttendance();
      await cubit.checkIn();

      expect(cubit.state, isA<CheckInFailure>());
      expect((cubit.state as CheckInFailure).message, 'Unauthorized');
    });

    test('releases busy and allows retry after check-in throws', () async {
      int calls = 0;
      final _FakeCheckInRepository repository = _FakeCheckInRepository(
        checkIn: () async {
          calls++;
          if (calls == 1) {
            throw Exception('Check-in failed unexpectedly.');
          }
          return Right<Failure, AttendanceEntity>(_attendance());
        },
      );
      final CheckInCubit cubit = _cubit(repository);
      addTearDown(cubit.close);

      await cubit.loadTodayAttendance();
      await cubit.checkIn();

      expect(cubit.state, isA<CheckInFailure>());
      expect((cubit.state as CheckInFailure).message, contains('Check-in'));

      await cubit.checkIn();

      expect(calls, 2);
      expect(cubit.state, isA<AttendanceLoaded>());
    });

    test('releases busy and allows retry after check-out throws', () async {
      int calls = 0;
      final _FakeCheckInRepository repository = _FakeCheckInRepository(
        todayAttendance: _attendance(),
        checkOut: () async {
          calls++;
          if (calls == 1) {
            throw Exception('Check-out failed unexpectedly.');
          }
          return Right<Failure, AttendanceEntity>(
            AttendanceEntity(
              message: 'Checked out.',
              checkInTime: _attendance().checkInTime,
              checkOutTime: DateTime(2026, 11, 15, 17),
            ),
          );
        },
      );
      final CheckInCubit cubit = _cubit(repository);
      addTearDown(cubit.close);

      await cubit.loadTodayAttendance();
      await cubit.checkOut();

      expect(cubit.state, isA<CheckInFailure>());
      expect((cubit.state as CheckInFailure).action, AttendanceAction.checkOut);

      await cubit.checkOut();

      expect(calls, 2);
      expect(cubit.state, isA<AttendanceLoaded>());
    });

    test(
      'releases busy and allows retry after attendance loading throws',
      () async {
        int loadCalls = 0;
        final _FakeCheckInRepository repository = _FakeCheckInRepository(
          getTodayAttendance: () async {
            loadCalls++;
            if (loadCalls == 1) throw Exception('Attendance load failed.');
            return const Right<Failure, AttendanceEntity?>(null);
          },
        );
        final CheckInCubit cubit = _cubit(repository);
        addTearDown(cubit.close);

        await cubit.loadTodayAttendance();

        expect(cubit.state, isA<AttendanceLoadFailure>());

        await cubit.loadTodayAttendance();

        expect(loadCalls, 2);
        expect(cubit.state, isA<AttendanceLoaded>());
      },
    );

    test(
      'does not repeat a successful action when response times are null',
      () async {
        final _FakeCheckInRepository repository = _FakeCheckInRepository(
          checkIn: () async => const Right<Failure, AttendanceEntity>(
            AttendanceEntity(message: 'Recorded.'),
          ),
        );
        final CheckInCubit cubit = _cubit(repository);
        addTearDown(cubit.close);

        await cubit.loadTodayAttendance();
        await cubit.checkIn();
        await cubit.checkIn();

        expect(repository.checkInCalls, 1);
      },
    );
  });
}

CheckInCubit _cubit(_FakeCheckInRepository repository) => CheckInCubit(
  CheckInUseCase(repository),
  CheckOutUseCase(repository),
  GetTodayAttendanceUseCase(repository),
);

class _FakeCheckInRepository implements CheckInRepository {
  _FakeCheckInRepository({
    this.todayAttendance,
    this._checkIn,
    this._checkOut,
    this._getTodayAttendance,
  });

  final AttendanceEntity? todayAttendance;
  final Future<Either<Failure, AttendanceEntity>> Function()? _checkIn;
  final Future<Either<Failure, AttendanceEntity>> Function()? _checkOut;
  final Future<Either<Failure, AttendanceEntity?>> Function()?
  _getTodayAttendance;
  int checkInCalls = 0;
  int checkOutCalls = 0;
  int todayCalls = 0;

  @override
  Future<Either<Failure, AttendanceEntity>> checkIn() {
    checkInCalls++;
    return _checkIn?.call() ??
        Future<Either<Failure, AttendanceEntity>>.value(
          Right<Failure, AttendanceEntity>(_attendance()),
        );
  }

  @override
  Future<Either<Failure, AttendanceEntity>> checkOut() {
    checkOutCalls++;
    return _checkOut?.call() ??
        Future<Either<Failure, AttendanceEntity>>.value(
          Right<Failure, AttendanceEntity>(_attendance()),
        );
  }

  @override
  Future<Either<Failure, AttendanceEntity?>> getTodayAttendance() {
    todayCalls++;
    final getTodayAttendance = _getTodayAttendance;
    if (getTodayAttendance != null) return getTodayAttendance();
    return Future<Either<Failure, AttendanceEntity?>>.value(
      Right<Failure, AttendanceEntity?>(todayAttendance),
    );
  }
}

AttendanceEntity _attendance() => AttendanceEntity(
  message: 'Attendance recorded.',
  uuid: 'attendance-uuid',
  date: DateTime(2026, 11, 15),
  checkInTime: DateTime(2026, 11, 15, 9, 12),
  checkOutTime: null,
  status: 'late',
  statusLabel: 'Late',
  delayMinutes: 12,
  checkInDistanceMeters: 24.15,
  branch: const BranchEntity(name: 'Cairo Main Branch', code: 'CAI-01'),
);
