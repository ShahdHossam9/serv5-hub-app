import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_history_entity.dart';
import 'package:serv5_hub/features/attendance/domain/repo/attendance_history_repository.dart';
import 'package:serv5_hub/features/attendance/domain/usecases/get_attendance_history_usecase.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/attendance_details_cubit.dart';
import 'package:serv5_hub/features/attendance/presentation/manager/attendance_details_state.dart';

void main() {
  group('AttendanceDetailsCubit', () {
    test('switches between today and history tabs', () async {
      final _FakeAttendanceHistoryRepository repository =
          _FakeAttendanceHistoryRepository();
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: const AttendanceDetailsState(showHistory: true),
        getAttendanceHistoryUseCase: GetAttendanceHistoryUseCase(repository),
      );
      addTearDown(cubit.close);

      cubit.selectHistory(false);

      expect(cubit.state.showHistory, isFalse);
      expect(repository.calls, isEmpty);
    });

    test('updates elapsed duration while checked in', () async {
      final DateTime checkInTime = DateTime(2026, 11, 15, 8);
      DateTime currentTime = checkInTime;
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: AttendanceDetailsState(
          isCheckedIn: true,
          checkInTime: checkInTime,
        ),
        getAttendanceHistoryUseCase: GetAttendanceHistoryUseCase(
          _FakeAttendanceHistoryRepository(),
        ),
        now: () => currentTime,
      );
      addTearDown(cubit.close);

      currentTime = checkInTime.add(const Duration(seconds: 5));
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(cubit.state.workingDuration, const Duration(seconds: 5));
    });

    test('lazily loads history once when the history tab is opened', () async {
      final _FakeAttendanceHistoryRepository repository =
          _FakeAttendanceHistoryRepository();
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: const AttendanceDetailsState(),
        getAttendanceHistoryUseCase: GetAttendanceHistoryUseCase(repository),
      );
      addTearDown(cubit.close);

      cubit.selectHistory(true, languageCode: 'en');
      await Future<void>.delayed(Duration.zero);

      expect(repository.calls, hasLength(1));
      expect(repository.calls.first['languageCode'], 'en');
      expect(repository.calls.first['status'], 'all');
      expect(cubit.state.hasLoadedHistory, isTrue);
      expect(cubit.state.historyPage, isNotNull);

      cubit.selectHistory(true, languageCode: 'en');
      await Future<void>.delayed(Duration.zero);

      expect(repository.calls, hasLength(1));
    });

    test('reloads history with each server filter', () async {
      final _FakeAttendanceHistoryRepository repository =
          _FakeAttendanceHistoryRepository();
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: const AttendanceDetailsState(),
        getAttendanceHistoryUseCase: GetAttendanceHistoryUseCase(repository),
      );
      addTearDown(cubit.close);

      await cubit.selectHistoryMonth('2026-10', languageCode: 'ar');
      expect(repository.calls.last['month'], '2026-10');

      await cubit.selectHistoryStatus('absent', languageCode: 'ar');
      expect(repository.calls.last['status'], 'absent');
      expect(repository.calls.last['month'], '2026-10');

      await cubit.selectHistoryDate('2026-10-14', languageCode: 'ar');
      expect(repository.calls.last['date'], '2026-10-14');
      expect(repository.calls.last['month'], isNull);

      await cubit.selectHistoryRange(
        from: '2026-10-01',
        to: '2026-10-31',
        languageCode: 'ar',
      );
      expect(repository.calls.last['fromDate'], '2026-10-01');
      expect(repository.calls.last['toDate'], '2026-10-31');
      expect(repository.calls.last['date'], isNull);

      await cubit.clearHistoryFilters(languageCode: 'ar');
      expect(repository.calls.last['status'], 'all');
      expect(repository.calls.last['fromDate'], isNull);
      expect(repository.calls.last['toDate'], isNull);
    });

    test('exposes history failures without losing the current tab', () async {
      final _FakeAttendanceHistoryRepository repository =
          _FakeAttendanceHistoryRepository(
            result: const Left<Failure, AttendanceHistoryPageEntity>(
              ServerFailure(' unable to load '),
            ),
          );
      final AttendanceDetailsCubit cubit = AttendanceDetailsCubit(
        initialState: const AttendanceDetailsState(showHistory: true),
        getAttendanceHistoryUseCase: GetAttendanceHistoryUseCase(repository),
      );
      addTearDown(cubit.close);

      cubit.selectHistory(true, languageCode: 'en');
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.showHistory, isTrue);
      expect(cubit.state.historyErrorMessage, ' unable to load ');
      expect(cubit.state.hasLoadedHistory, isFalse);
      expect(cubit.state.isHistoryLoading, isFalse);
    });
  });
}

class _FakeAttendanceHistoryRepository implements AttendanceHistoryRepository {
  _FakeAttendanceHistoryRepository({this.result});

  final Either<Failure, AttendanceHistoryPageEntity>? result;
  final List<Map<String, dynamic>> calls = <Map<String, dynamic>>[];

  @override
  Future<Either<Failure, AttendanceHistoryPageEntity>> getHistory({
    String? month,
    int? year,
    String? fromDate,
    String? toDate,
    String? from,
    String? to,
    String? date,
    String? status,
    required String languageCode,
  }) async {
    calls.add(<String, dynamic>{
      'month': month,
      'year': year,
      'fromDate': fromDate,
      'toDate': toDate,
      'from': from,
      'to': to,
      'date': date,
      'status': status,
      'languageCode': languageCode,
    });
    return result ?? Right<Failure, AttendanceHistoryPageEntity>(_page());
  }
}

AttendanceHistoryPageEntity _page() {
  return AttendanceHistoryPageEntity(
    header: const AttendanceHistoryHeaderEntity(selectedMonthKey: '2026-11'),
    availableMonths: const <AttendanceHistoryMonthEntity>[],
    previousDays: const <AttendanceHistoryDayEntity>[
      AttendanceHistoryDayEntity(
        date: '2026-11-14',
        dayDateLabel: '14 November 2026',
        timeRange: '08:00 - 17:00',
        durationLabel: '9h',
        status: 'present',
        statusLabel: 'Present',
      ),
    ],
    statistics: const AttendanceHistoryStatisticsEntity(
      totalDays: 16,
      presentDays: 14,
      lateDays: 2,
      absentDays: 0,
      permissionDays: 0,
      leaveDays: 1,
      weekendDays: 4,
      totalDelayMinutes: 35,
      totalWorkMinutes: 5120,
      totalWorkHours: 85.3,
    ),
  );
}
