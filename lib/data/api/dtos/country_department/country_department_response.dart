class CountryDepartmentResponse {
  final bool success;
  final List<CountryDepartmentDataResponse>? data;
  final int? errorCode;

  CountryDepartmentResponse({required this.success, this.data, this.errorCode});

  factory CountryDepartmentResponse.fromJson(Map<String, dynamic> json) =>
      CountryDepartmentResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? (json['data'] as List)
                  .map((e) => CountryDepartmentDataResponse.fromJson(e))
                  .toList()
            : [],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.map((e) => e.toJson()).toList(),
    'errorCode': errorCode,
  };
}

class CountryDepartmentDataResponse {
  final int countryDepartmentId;
  final int countryId;
  final int countryEntryNumber;
  final String name;
  final String code;
  final double latitude;
  final double longitude;

  CountryDepartmentDataResponse({
    required this.countryDepartmentId,
    required this.countryId,
    required this.countryEntryNumber,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });

  factory CountryDepartmentDataResponse.fromJson(Map<String, dynamic> json) =>
      CountryDepartmentDataResponse(
        countryDepartmentId: json['countryDepartmentId'],
        countryId: json['countryId'],
        countryEntryNumber: json['countryEntryNumber'],
        name: json['name'],
        code: json['code'],
        latitude: json['latitude'],
        longitude: json['longitude'],
      );

  Map<String, dynamic> toJson() => {
    'countryDepartmentId': countryDepartmentId,
    'countryId': countryId,
    'countryEntryNumber': countryEntryNumber,
    'name': name,
    'code': code,
    'latitude': latitude,
    'longitude': longitude,
  };
}
