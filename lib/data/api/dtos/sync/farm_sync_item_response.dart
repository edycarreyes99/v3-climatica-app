import 'package:v3_climatica_app/core/enums/farm_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/farm_tenure_enum.dart';

class FarmSyncItemResponse {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final FarmMeasurementUnitEnum unitOfMeasurement;
  final FarmTenureEnum tenure;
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
    required this.unitOfMeasurement,
    required this.tenure,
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
    "unitOfMeasurement": unitOfMeasurement.value,
    "tenure": tenure.value,
    "departmentId": departmentId,
    "farmId": farmId,
    "userId": userId,
    "countryId": countryId,
    "uuid": uuid,
  };

  factory FarmSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return FarmSyncItemResponse(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: double.tryParse(json['plantingArea'].toString()) ?? 0.0,
      unitOfMeasurement: json['unitOfMeasurement'] != null
          ? FarmMeasurementUnitEnum.values.firstWhere(
              (element) => element.value == json['unitOfMeasurement'],
            )
          : FarmMeasurementUnitEnum.hectare,
      tenure: json['tenure'] != null
          ? FarmTenureEnum.values.firstWhere(
              (element) => element.value == json['tenure'],
            )
          : FarmTenureEnum.owned,
      departmentId: json['departmentId'],
      farmId: json['farmId'] ?? 0,
      userId: json['userId'] ?? 0,
      countryId: json['countryId'] ?? 0,
      uuid: json['uuid'] ?? "",
    );
  }
}
