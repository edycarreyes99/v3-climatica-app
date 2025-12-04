class FarmModel {
  final int farmId;
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnit;
  final int landTenure;
  final int departmentId;
  final int countryId;
  final int userId;
  final String uuid;

  FarmModel({
    required this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnit,
    required this.landTenure,
    required this.departmentId,
    required this.countryId,
    required this.userId,
    required this.uuid,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) => FarmModel(
    farmId: json["farmId"] ?? 0,
    latitude: json["latitude"] ?? 0.0,
    longitude: json["longitude"] ?? 0.0,
    name: json["name"] ?? "",
    plantingArea: json["plantingArea"] ?? 0.0,
    measurementUnit: json["measurementUnit"] ?? 0,
    landTenure: json["landTenure"] ?? 0,
    departmentId: json["departmentId"] ?? 1,
    countryId: json["countryId"] ?? 1,
    userId: json["userId"] ?? 1,
    uuid: json["uuid"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "farmId": farmId,
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnit": measurementUnit,
    "landTenure": landTenure,
    "departmentId": departmentId,
    "countryId": countryId,
    "userId": userId,
    "uuid": uuid,
  };
}
