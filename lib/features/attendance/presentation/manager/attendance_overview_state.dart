import '../../domain/entities/attendance_overview_entity.dart';

class AttendanceOverviewState {
  const AttendanceOverviewState({
    required this.fromDate,
    required this.toDate,
    this.status = 'all',
    this.employeeId,
    this.page = 1,
    this.data,
    this.selectedEmployee,
    this.isLoading = false,
    this.errorMessage,
    this.employees = const <AttendanceOverviewEmployeeEntity>[],
    this.isLoadingEmployees = false,
    this.areEmployeesComplete = false,
    this.employeeOptionsError,
    this.employeeOptionsFilterKey,
    this.employeeOptionsNextPage = 1,
    this.employeeOptionsLastPage,
  });

  final String fromDate, toDate, status;
  final int? employeeId;
  final int page;
  final AttendanceOverviewEntity? data;
  final AttendanceOverviewEmployeeEntity? selectedEmployee;
  final bool isLoading;
  final String? errorMessage;
  final List<AttendanceOverviewEmployeeEntity> employees;
  final bool isLoadingEmployees;
  final bool areEmployeesComplete;
  final String? employeeOptionsError;
  final String? employeeOptionsFilterKey;
  final int employeeOptionsNextPage;
  final int? employeeOptionsLastPage;

  AttendanceOverviewState copyWith({
    String? fromDate,
    String? toDate,
    String? status,
    int? employeeId,
    bool clearEmployee = false,
    int? page,
    AttendanceOverviewEntity? data,
    bool clearData = false,
    AttendanceOverviewEmployeeEntity? selectedEmployee,
    bool clearSelectedEmployee = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<AttendanceOverviewEmployeeEntity>? employees,
    bool clearEmployees = false,
    bool? isLoadingEmployees,
    bool? areEmployeesComplete,
    String? employeeOptionsError,
    bool clearEmployeeOptionsError = false,
    String? employeeOptionsFilterKey,
    int? employeeOptionsNextPage,
    int? employeeOptionsLastPage,
    bool clearEmployeeOptionsLastPage = false,
  }) => AttendanceOverviewState(
    fromDate: fromDate ?? this.fromDate,
    toDate: toDate ?? this.toDate,
    status: status ?? this.status,
    employeeId: clearEmployee ? null : employeeId ?? this.employeeId,
    page: page ?? this.page,
    data: clearData ? null : data ?? this.data,
    selectedEmployee: clearSelectedEmployee
        ? null
        : selectedEmployee ?? this.selectedEmployee,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    employees: clearEmployees
        ? const <AttendanceOverviewEmployeeEntity>[]
        : employees ?? this.employees,
    isLoadingEmployees: isLoadingEmployees ?? this.isLoadingEmployees,
    areEmployeesComplete: areEmployeesComplete ?? this.areEmployeesComplete,
    employeeOptionsError: clearEmployeeOptionsError
        ? null
        : employeeOptionsError ?? this.employeeOptionsError,
    employeeOptionsFilterKey:
        employeeOptionsFilterKey ?? this.employeeOptionsFilterKey,
    employeeOptionsNextPage:
        employeeOptionsNextPage ?? this.employeeOptionsNextPage,
    employeeOptionsLastPage: clearEmployeeOptionsLastPage
        ? null
        : employeeOptionsLastPage ?? this.employeeOptionsLastPage,
  );
}
