class DepartmentSyncItemResponse {
  final int departmentId;
  final int countryId;
  final String name;
  final String code;
  final double latitude;
  final double longitude;

  DepartmentSyncItemResponse({
    required this.departmentId,
    required this.countryId,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });

  factory DepartmentSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DepartmentSyncItemResponse(
      departmentId: json['departmentId'] ?? 0,
      countryId: json['countryId'] ?? "",
      name: json['name'] ?? "Managua",
      code: json['code'] ?? "NI-MN",
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'departmentId': departmentId,
    'countryId': countryId,
    'name': name,
    'code': code,
    'latitude': latitude,
    'longitude': longitude,
  };
}
