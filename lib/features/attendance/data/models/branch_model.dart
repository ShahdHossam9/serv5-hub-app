import '../../domain/entities/branch_entity.dart';

class BranchModel {
  const BranchModel({
    this.name,
    this.code,
    this.latitude,
    this.longitude,
    this.radiusMeters,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      name: json['name'] is String ? json['name'] as String : null,
      code: json['code'] is String ? json['code'] as String : null,
      latitude: _number(json['lat'] ?? json['latitude']),
      longitude: _number(json['lng'] ?? json['longitude']),
      radiusMeters: _number(json['radius_meters']),
    );
  }

  final String? name;
  final String? code;
  final double? latitude;
  final double? longitude;
  final double? radiusMeters;

  BranchEntity toEntity() => BranchEntity(
    name: name,
    code: code,
    latitude: latitude,
    longitude: longitude,
    radiusMeters: radiusMeters,
  );
}

double? _number(dynamic value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}
