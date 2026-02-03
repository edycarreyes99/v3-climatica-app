import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';

class LocationResultModel {
  final LatLng position;
  final double? altitude;
  final DepartmentModel? department;

  const LocationResultModel({
    required this.position,
    this.altitude,
    this.department,
  });
}
