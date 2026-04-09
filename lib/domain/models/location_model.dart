class LocationModel {
  final int locationId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final int measurementUnitId;
  final int departmentId;
  final int countryId;
  final int userId;
  final String uuid;
  final bool status;
  final String? departmentName;
  final String? measurementUnitName;

  LocationModel({
    required this.locationId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.departmentId,
    required this.countryId,
    required this.userId,
    required this.uuid,
    required this.status,
    this.departmentName,
    this.measurementUnitName,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        locationId: json["locationId"] ?? 0,
        name: json["name"] ?? "",
        latitude: (json["latitude"] as num?)?.toDouble() ?? 0.0,
        longitude: (json["longitude"] as num?)?.toDouble() ?? 0.0,
        plantingArea: (json["plantingArea"] as num?)?.toDouble() ?? 0.0,
        measurementUnitId: json["measurementUnitId"] ?? 0,
        departmentId: json["departmentId"] ?? 0,
        countryId: json["countryId"] ?? 0,
        userId: json["userId"] ?? 1,
        uuid: json["uuid"] ?? "",
        status: json["status"] ?? true,
        departmentName: json["departmentName"],
        measurementUnitName: json["measurementUnitName"],
      );

  Map<String, dynamic> toJson() => {
        "locationId": locationId,
        "name": name,
        "latitude": latitude,
        "longitude": longitude,
        "plantingArea": plantingArea,
        "measurementUnitId": measurementUnitId,
        "departmentId": departmentId,
        "countryId": countryId,
        "userId": userId,
        "uuid": uuid,
        "status": status,
        "departmentName": departmentName,
        "measurementUnitName": measurementUnitName,
      };
}
