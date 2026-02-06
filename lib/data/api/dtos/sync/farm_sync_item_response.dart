class FarmSyncItemResponse {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final String? departamentName;
  final int farmId;
  final int userId;
  final String uuid;

  FarmSyncItemResponse({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    this.departmentId,
    this.departamentName,
    required this.farmId,
    required this.userId,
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
    "farmId": farmId,
    "userId": userId,
    "uuid": uuid,
  };

  factory FarmSyncItemResponse.fromJson(Map<String, dynamic> json)  {
    return FarmSyncItemResponse(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: double.tryParse(json['plantingArea'].toString()) ?? 0.0,
      measurementUnitId: json['measurementUnitId'] ?? 1,
      landTenureId: json['landTenureId'] ?? 1,
      departmentId: json['departmentId'],
      departamentName: json['departamentName'],
      farmId: json['farmId'] ?? 0,
      userId: json['userId'] ?? 0,
      uuid: json['uuid'] ?? "",
    );
  }
}
