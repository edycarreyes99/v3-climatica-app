import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';

class MapResultModel {
  final LatLng position;
  final double? altitude;
  final DepartmentModel? department;

  const MapResultModel({
    required this.position,
    this.altitude,
    this.department,
  });
}
