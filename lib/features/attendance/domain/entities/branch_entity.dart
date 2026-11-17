class BranchEntity {
  const BranchEntity({
    this.name,
    this.code,
    this.latitude,
    this.longitude,
    this.radiusMeters,
  });

  final String? name;
  final String? code;
  final double? latitude;
  final double? longitude;
  final double? radiusMeters;
}
