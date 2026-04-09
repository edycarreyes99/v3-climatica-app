class LocationSyncItemResponse {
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

  LocationSyncItemResponse({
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
  });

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
      };

  factory LocationSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return LocationSyncItemResponse(
      locationId: json['locationId'] ?? 0,
      name: json['name'] ?? "",
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      plantingArea: (json['plantingArea'] as num?)?.toDouble() ?? 0.0,
      measurementUnitId: json['measurementUnitId'] ?? 1,
      departmentId: json['departmentId'] ?? 0,
      countryId: json['countryId'] ?? 0,
      userId: json['userId'] ?? 0,
      uuid: json['uuid'] ?? "",
      status: json['status'] ?? true,
    );
  }
}
