class LocationInsertResponse {
  final bool success;
  final String? message;
  final LocationInsertData? data;

  LocationInsertResponse({
    required this.success,
    this.message,
    this.data,
  });

  factory LocationInsertResponse.fromJson(Map<String, dynamic> json) {
    return LocationInsertResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null
          ? LocationInsertData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class LocationInsertData {
  final int locationId;
  final String name;
  final double plantingArea;
  final int measurementUnit;
  final int countryId;
  final int? departmentId;
  final bool status;

  LocationInsertData({
    required this.locationId,
    required this.name,
    required this.plantingArea,
    required this.measurementUnit,
    required this.countryId,
    this.departmentId,
    required this.status,
  });

  factory LocationInsertData.fromJson(Map<String, dynamic> json) {
    return LocationInsertData(
      locationId: json['locationId'] as int,
      name: json['name'] as String,
      plantingArea: (json['plantingArea'] as num).toDouble(),
      measurementUnit: json['measurementUnit'] as int,
      countryId: json['countryId'] as int,
      departmentId: json['departmentId'] as int?,
      status: json['status'] as bool,
    );
  }
}
