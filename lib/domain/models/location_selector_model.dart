class LocationSelectorModel {
  final int locationId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final String? departmentName;
  final String? measurementUnitName;

  LocationSelectorModel({
    required this.locationId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    this.departmentName,
    this.measurementUnitName,
  });
}
