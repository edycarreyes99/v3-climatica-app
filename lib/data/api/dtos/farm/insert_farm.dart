class InsertFarm {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int unitOfMeasurement;
  final int tenure;
  final int? departmentId;
  final String uuid;

  InsertFarm({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
    this.departmentId,
    required this.uuid,
  });

  Map<String, dynamic> toJson() => {
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "unitOfMeasurement": unitOfMeasurement,
    "tenure": tenure,
    "departmentId": departmentId,
    "uuid": uuid,
  };

  factory InsertFarm.fromJson(Map<String, dynamic> json) {
    return InsertFarm(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: json['plantingArea'] ?? 0,
      unitOfMeasurement: json['unitOfMeasurement'] ?? 0,
      tenure: json['tenure'] ?? 0,
      departmentId: json['departmentId'] ?? 0,
      uuid: json['uuid'] ?? '',
    );
  }
}
