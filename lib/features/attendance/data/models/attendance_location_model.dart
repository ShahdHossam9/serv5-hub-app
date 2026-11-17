import '../../domain/entities/attendance_location_entity.dart';

class AttendanceLocationModel {
  const AttendanceLocationModel({this.latitude, this.longitude, this.label});

  factory AttendanceLocationModel.fromValue(dynamic value) {
    if (value is String) {
      return AttendanceLocationModel(label: value);
    }
    if (value is Map) {
      final Map<String, dynamic> json = Map<String, dynamic>.from(value);
      return AttendanceLocationModel(
        latitude: _number(json['latitude'] ?? json['lat']),
        longitude: _number(json['longitude'] ?? json['lng']),
        label: json['label'] is String ? json['label'] as String : null,
      );
    }
    return const AttendanceLocationModel();
  }

  final double? latitude;
  final double? longitude;
  final String? label;

  AttendanceLocationEntity toEntity() => AttendanceLocationEntity(
    latitude: latitude,
    longitude: longitude,
    label: label,
  );
}

double? _number(dynamic value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}
