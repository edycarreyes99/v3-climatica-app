class InsertFarm {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnit;
  final int landTenure;
  final int? departmentId;
  final String uuid;

  InsertFarm({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnit,
    required this.landTenure,
    this.departmentId,
    required this.uuid,
  });

  Map<String, dynamic> toJson() => {
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnit": measurementUnit,
    "landTenure": landTenure,
    "departmentId": departmentId,
    "uuid": uuid,
  };

  factory InsertFarm.fromJson(Map<String, dynamic> json) {
    return InsertFarm(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: json['plantingArea'] ?? 0,
      measurementUnit: json['measurementUnit'] ?? 0,
      landTenure: json['landTenure'] ?? 0,
      departmentId: json['departmentId'] ?? 0,
      uuid: json['uuid'] ?? '',
    );
  }
}
