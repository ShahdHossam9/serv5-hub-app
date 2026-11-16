import 'attendance_model.dart';

class AttendanceSummaryModel {
  const AttendanceSummaryModel(this.todayAttendance);

  factory AttendanceSummaryModel.fromJson(
    Map<String, dynamic> json, {
    required DateTime date,
  }) {
    final List<Map<String, dynamic>> candidates = <Map<String, dynamic>>[];
    final List<dynamic> pending = <dynamic>[json['data'] ?? json];
    final Set<Object> visited = <Object>{};

    while (pending.isNotEmpty) {
      final dynamic value = pending.removeLast();
      if (value is Map) {
        if (!visited.add(value)) continue;
        final Map<String, dynamic> map = Map<String, dynamic>.from(value);
        if (map.containsKey('check_in_time') ||
            map.containsKey('check_out_time')) {
          candidates.add(map);
        }
        pending.addAll(
          map.values.where((dynamic item) => item is Map || item is List),
        );
      } else if (value is List) {
        if (!visited.add(value)) continue;
        pending.addAll(
          value.where((dynamic item) => item is Map || item is List),
        );
      }
    }

    for (final Map<String, dynamic> candidate in candidates) {
      final AttendanceModel attendance = AttendanceModel.fromJson(candidate);
      final DateTime? recordDate = attendance.date ?? attendance.checkInTime;
      if (recordDate == null ||
          (recordDate.year == date.year &&
              recordDate.month == date.month &&
              recordDate.day == date.day)) {
        return AttendanceSummaryModel(attendance);
      }
    }
    return const AttendanceSummaryModel(null);
  }

  final AttendanceModel? todayAttendance;
}
