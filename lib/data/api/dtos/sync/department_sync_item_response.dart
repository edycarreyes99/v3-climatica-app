class DepartmentSyncItemResponse {
  final int departmentId;
  final int countryId;
  final int countryEntryNumber;
  final String name;
  final String code;
  final double latitude;
  final double longitude;

  DepartmentSyncItemResponse({
    required this.departmentId,
    required this.countryId,
    required this.countryEntryNumber,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });

  factory DepartmentSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DepartmentSyncItemResponse(
      departmentId: json['departmentId'] ?? 0,
      countryId: json['countryId'] ?? "",
      countryEntryNumber: json['countryEntryNumber'] ?? 505,
      name: json['name'] ?? "Managua",
      code: json['code'] ?? "NI-MN",
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'departmentId': departmentId,
    'countryId': countryId,
    'countryEntryNumber': countryEntryNumber,
    'name': name,
    'code': code,
    'latitude': latitude,
    'longitude': longitude,
  };
}