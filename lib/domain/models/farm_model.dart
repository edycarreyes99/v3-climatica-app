class FarmModel {
  final int farmId;
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int? departmentId;
  final String? departmentName;
  final int userId;
  final String uuid;
  final String? measurementUnitName;
  final String? cropsNames;

  FarmModel({
    required this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.departmentId,
    required this.departmentName,
    required this.userId,
    required this.uuid,
    this.measurementUnitName,
    this.cropsNames,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) => FarmModel(
    farmId: json["farmId"] ?? 0,
    latitude: json["latitude"] ?? 0.0,
    longitude: json["longitude"] ?? 0.0,
    name: json["name"] ?? "",
    plantingArea: json["plantingArea"] ?? 0.0,
    measurementUnitId: json["measurementUnitId"] ?? 0,
    departmentId: json["departmentId"] ?? 0,
    departmentName: json["departmentName"] ?? '',
    userId: json["userId"] ?? 1,
    uuid: json["uuid"] ?? "",
    measurementUnitName: json["measurementUnitName"],
    cropsNames: json["cropsNames"],
  );

  Map<String, dynamic> toJson() => {
    "farmId": farmId,
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnitId": measurementUnitId,
    "departmentId": departmentId,
    "departmentName": departmentName,
    "userId": userId,
    "uuid": uuid,
    "measurementUnitName": measurementUnitName,
    "cropsNames": cropsNames,
  };
}
