class FarmUpdateDto {
  final int farmId;
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final String? departamentName;
  final String uuid;
  final List<int> farmCrops;
  final List<int> farmLivestock;
  final List<int> farmPastures;

  FarmUpdateDto({
    required this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    this.departmentId,
    this.departamentName,
    required this.uuid,
    required this.farmCrops,
    required this.farmLivestock,
    required this.farmPastures,
  });

  Map<String, dynamic> toJson() => {
    "farmId": farmId,
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnitId": measurementUnitId,
    "landTenureId": landTenureId,
    "departmentId": departmentId,
    "departamentName": departamentName,
    "uuid": uuid,
    "farmCrops": farmCrops,
    "farmLivestock": farmLivestock,
    "farmPastures": farmPastures,
  };
}
