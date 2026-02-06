class FarmModel {
  final int farmId;
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final String? departmentName;
  final int userId;
  final String uuid;

  FarmModel({
    required this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    required this.departmentId,
    required this.departmentName,
    required this.userId,
    required this.uuid,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) => FarmModel(
    farmId: json["farmId"] ?? 0,
    latitude: json["latitude"] ?? 0.0,
    longitude: json["longitude"] ?? 0.0,
    name: json["name"] ?? "",
    plantingArea: json["plantingArea"] ?? 0.0,
    measurementUnitId: json["measurementUnitId"] ?? 0,
    landTenureId: json["landTenureId"] ?? 0,
    departmentId: json["departmentId"] ?? 0,
    departmentName: json["departmentName"] ?? '',
    userId: json["userId"] ?? 1,
    uuid: json["uuid"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "farmId": farmId,
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnitId": measurementUnitId,
    "landTenureId": landTenureId,
    "departmentId": departmentId,
    "departmentName": departmentName,
    "userId": userId,
    "uuid": uuid,
  };
}
