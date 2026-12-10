import '../../domain/entities/absence_entity.dart';

class AbsencePageModel extends AbsencePageEntity {
  const AbsencePageModel({
    required super.absences,
    required super.totalAbsences,
    required super.currentPage,
    required super.lastPage,
    required super.perPage,
    required super.total,
    required super.filterDate,
  });

  factory AbsencePageModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawAbsences = json['data'] is List
        ? json['data'] as List<dynamic>
        : const <dynamic>[];
    final Map<String, dynamic> meta = _map(json['meta']) ?? const {};
    final Map<String, dynamic> pagination =
        _map(meta['pagination']) ?? const {};
    final Map<String, dynamic> filters = _map(meta['filters']) ?? const {};
    final List<AbsenceEntity> absences = rawAbsences
        .whereType<Map>()
        .map((Map value) => _absence(Map<String, dynamic>.from(value)))
        .toList(growable: false);

    return AbsencePageModel(
      absences: absences,
      totalAbsences: _int(meta['total_absences']) ?? absences.length,
      currentPage: _int(pagination['current_page']) ?? 1,
      lastPage: _int(pagination['last_page']) ?? 1,
      perPage: _int(pagination['per_page']) ?? absences.length,
      total: _int(pagination['total']) ?? absences.length,
      filterDate: _string(filters['date']),
    );
  }

  AbsencePageEntity toEntity() => AbsencePageEntity(
    absences: absences,
    totalAbsences: totalAbsences,
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPage,
    total: total,
    filterDate: filterDate,
  );
}

AbsenceEntity _absence(Map<String, dynamic> json) {
  final Map<String, dynamic> employee = _map(json['employee']) ?? const {};
  final Map<String, dynamic> branch = _map(employee['branch']) ?? const {};
  return AbsenceEntity(
    id: _int(json['id']),
    date: _string(json['date']) ?? '',
    status: _string(json['status']) ?? '',
    employee: AbsenceEmployeeEntity(
      id: _int(employee['id']),
      name: _string(employee['name']) ?? '',
      email: _string(employee['email']) ?? '',
      employeeNumber: _string(employee['employee_number']) ?? '',
      role: _string(employee['role']) ?? '',
      branchId: _int(branch['id']),
      branchName: _string(branch['name']) ?? '',
    ),
  );
}

Map<String, dynamic>? _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

String? _string(dynamic value) => value?.toString();

int? _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
