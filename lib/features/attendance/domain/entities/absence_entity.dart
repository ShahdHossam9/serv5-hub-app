class AbsenceEntity {
  const AbsenceEntity({
    required this.id,
    required this.date,
    required this.status,
    required this.employee,
  });

  final int? id;
  final String date;
  final String status;
  final AbsenceEmployeeEntity employee;
}

class AbsenceEmployeeEntity {
  const AbsenceEmployeeEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.employeeNumber,
    required this.role,
    required this.branchId,
    required this.branchName,
  });

  final int? id;
  final String name;
  final String email;
  final String employeeNumber;
  final String role;
  final int? branchId;
  final String branchName;
}

class AbsencePageEntity {
  const AbsencePageEntity({
    required this.absences,
    required this.totalAbsences,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.filterDate,
  });

  final List<AbsenceEntity> absences;
  final int totalAbsences;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? filterDate;

  bool get hasMore => currentPage < lastPage;
}
