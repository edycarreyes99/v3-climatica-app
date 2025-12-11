class FarmInsert {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final String uuid;

  FarmInsert({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    this.departmentId,
    required this.uuid,
  });

  Map<String, dynamic> toJson() => {
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnitId": measurementUnitId,
    "landTenureId": landTenureId,
    "departmentId": departmentId,
    "uuid": uuid,
  };

  factory FarmInsert.fromJson(Map<String, dynamic> json) {
    return FarmInsert(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: json['plantingArea'] ?? 0,
      measurementUnitId: json['measurementUnitId'] ?? 0,
      landTenureId: json['landTenureId'] ?? 0,
      departmentId: json['departmentId'] ?? 0,
      uuid: json['uuid'] ?? '',
    );
  }
}
