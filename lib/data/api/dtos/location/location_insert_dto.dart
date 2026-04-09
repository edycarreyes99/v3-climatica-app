class LocationInsertDto {
  final double latitude;
  final double longitude;
  final int? departmentId;
  final String uuid;

  LocationInsertDto({
    required this.latitude,
    required this.longitude,
    this.departmentId,
    required this.uuid,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'departmentId': departmentId,
      'uuid': uuid,
    };
  }
}
