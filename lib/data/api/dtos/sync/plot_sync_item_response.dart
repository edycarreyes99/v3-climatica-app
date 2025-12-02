import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';

class PlotSyncItemResponse {
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final PlotMeasurementUnitEnum unitOfMeasurement;
  final PlotTenureEnum tenure;
  final int? departmentId;
  final int plotId;
  final int userId;
  final int countryId;
  final String uuid;

  PlotSyncItemResponse({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
    this.departmentId,
    required this.plotId,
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
    "plotId": plotId,
    "userId": userId,
    "countryId": countryId,
    "uuid": uuid,
  };

  factory PlotSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return PlotSyncItemResponse(
      latitude: json['latitude'] ?? 0,
      longitude: json['longitude'] ?? 0,
      name: json['name'] ?? "",
      plantingArea: double.tryParse(json['plantingArea'].toString()) ?? 0.0,
      unitOfMeasurement: json['unitOfMeasurement'] != null
          ? PlotMeasurementUnitEnum.values.firstWhere(
              (element) => element.value == json['unitOfMeasurement'],
            )
          : PlotMeasurementUnitEnum.hectare,
      tenure: json['tenure'] != null
          ? PlotTenureEnum.values.firstWhere(
              (element) => element.value == json['tenure'],
            )
          : PlotTenureEnum.owned,
      departmentId: json['departmentId'],
      plotId: json['plotId'] ?? 0,
      userId: json['userId'] ?? 0,
      countryId: json['countryId'] ?? 0,
      uuid: json['uuid'] ?? "",
    );
  }
}
