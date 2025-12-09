import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/locator.dart';

class FarmSyncItemResponse {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final int farmId;
  final int userId;
  final int countryId;
  final String uuid;

  FarmSyncItemResponse({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    this.departmentId,
    required this.farmId,
    required this.userId,
    required this.countryId,
    required this.uuid,
  });

  Map<String, dynamic> toJson() => {
    "latitude": latitude,
    "longitude": longitude,
    "name": name,
    "plantingArea": plantingArea,
    "measurementUnitId": measurementUnitId,
    "landTenureId": landTenureId,
    "departmentId": departmentId,
    "farmId": farmId,
    "userId": userId,
    "countryId": countryId,
    "uuid": uuid,
  };

  factory FarmSyncItemResponse.fromJson(Map<String, dynamic> json)  {
    final measurementUnitRepository = locator<MeasurementUnitRepository>();
    final measurementUnit = measurementUnitRepository.getById(json['measurementUnit'] ?? 1);
    return FarmSyncItemResponse(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: double.tryParse(json['plantingArea'].toString()) ?? 0.0,
      measurementUnitId: json['measurementUnitId'] ?? 1,
      landTenureId: json['landTenureId'] ?? 1,
      departmentId: json['departmentId'],
      farmId: json['farmId'] ?? 0,
      userId: json['userId'] ?? 0,
      countryId: json['countryId'] ?? 0,
      uuid: json['uuid'] ?? "",
    );
  }
}
