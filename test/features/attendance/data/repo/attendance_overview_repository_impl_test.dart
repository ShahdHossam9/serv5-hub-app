import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/failure/failures.dart';
import 'package:serv5_hub/features/attendance/data/datasource/attendance_overview_remote_data_source.dart';
import 'package:serv5_hub/features/attendance/data/repo/attendance_overview_repository_impl.dart';
import 'package:serv5_hub/features/attendance/domain/entities/attendance_overview_entity.dart';

void main() {
  test(
    'returns parsed employee overview from the remote data source',
    () async {
      final source = _OverviewSource(_sampleEmployeePage);
      final result = await AttendanceOverviewRepositoryImpl(source).getOverview(
        fromDate: '2026-12-01',
        toDate: '2026-12-09',
        employeeId: 4,
        languageCode: 'ar',
      );
      expect(result.isRight(), isTrue);
      expect(
        result
            .getOrElse(() => throw StateError('expected data'))
            .records
            .single
            .status,
        'absent',
      );
      expect(source.requestedEmployeeId, 4);
    },
  );

  test(
    'preserves authorization errors without converting them to session errors',
    () async {
      final source = _OverviewSourceFailure(
        const ServerFailure(
          'Forbidden. Admin privileges are required to view company attendance overview.',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        ),
      );
      final result = await AttendanceOverviewRepositoryImpl(source).getOverview(
        fromDate: '2026-12-01',
        toDate: '2026-12-09',
        languageCode: 'ar',
      );
      expect(result.isLeft(), isTrue);
      expect(
        result
            .swap()
            .getOrElse(() => throw StateError('expected failure'))
            .statusCode,
        403,
      );
    },
  );
}

class _OverviewSource implements AttendanceOverviewRemoteDataSource {
  _OverviewSource(this.page);
  final AttendanceOverviewEntity page;
  int? requestedEmployeeId;

  @override
  Future<AttendanceOverviewEntity> getOverview({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  }) async {
    requestedEmployeeId = employeeId;
    return this.page;
  }
}

class _OverviewSourceFailure implements AttendanceOverviewRemoteDataSource {
  _OverviewSourceFailure(this.failure);
  final Failure failure;

  @override
  Future<AttendanceOverviewEntity> getOverview({
    required String fromDate,
    required String toDate,
    String status = 'all',
    int? employeeId,
    int? branchId,
    int page = 1,
    int perPage = 15,
    required String languageCode,
  }) => Future<AttendanceOverviewEntity>.error(failure);
}

const AttendanceOverviewEntity _sampleEmployeePage = AttendanceOverviewEntity(
  records: <AttendanceOverviewRecordEntity>[
    AttendanceOverviewRecordEntity(
      date: '2026-12-01',
      dayName: 'Tuesday',
      status: 'absent',
      statusLabel: 'Absent',
      employee: AttendanceOverviewEmployeeEntity(
        id: 4,
        uuid: null,
        name: 'Maryam Tarek',
        email: null,
        employeeCode: 'EMP-0003',
        role: null,
        branchName: null,
      ),
      checkIn: null,
      checkOut: null,
      checkInTime: null,
      checkOutTime: null,
      delayMinutes: 0,
      workMinutes: 0,
      workHours: 0,
      hourlyDetails: null,
      note: null,
    ),
  ],
  summary: AttendanceOverviewSummaryEntity(
    totalRecords: 7,
    presentCount: 0,
    inProgressCount: 0,
    lateCount: 0,
    absentCount: 7,
    leaveCount: 0,
    permissionCount: 0,
    totalDelayMinutes: 0,
    totalWorkMinutes: 0,
    totalWorkHours: 0,
    formattedWorkTime: '0h 00m',
    formattedDelayTime: '0h 00m',
  ),
  pagination: AttendanceOverviewPaginationEntity(
    currentPage: 1,
    lastPage: 1,
    perPage: 15,
    total: 7,
  ),
  filters: AttendanceOverviewFiltersEntity(
    fromDate: '2026-12-01',
    toDate: '2026-12-09',
    status: 'all',
    employeeId: '4',
    branchId: null,
  ),
);
