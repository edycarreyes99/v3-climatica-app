class DepartmentResponse {
  final bool success;
  final List<DepartmentDataResponse>? data;
  final int? errorCode;

  DepartmentResponse({required this.success, this.data, this.errorCode});

  factory DepartmentResponse.fromJson(Map<String, dynamic> json) =>
      DepartmentResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? (json['data'] as List)
                  .map((e) => DepartmentDataResponse.fromJson(e))
                  .toList()
            : [],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.map((e) => e.toJson()).toList(),
    'errorCode': errorCode,
  };
}

class DepartmentDataResponse {
  final int departmentId;
  final int countryId;
  final int countryEntryNumber;
  final String name;
  final String code;
  final double latitude;
  final double longitude;

  DepartmentDataResponse({
    required this.departmentId,
    required this.countryId,
    required this.countryEntryNumber,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });

  factory DepartmentDataResponse.fromJson(Map<String, dynamic> json) =>
      DepartmentDataResponse(
        departmentId: json['departmentId'],
        countryId: json['countryId'],
        countryEntryNumber: json['countryEntryNumber'],
        name: json['name'],
        code: json['code'],
        latitude: json['latitude'],
        longitude: json['longitude'],
      );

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
