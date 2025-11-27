import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';

class PlotModel {
  final int plotId;
  final double lat;
  final double long;
  final String name;
  final double plantingArea;
  final int unitOfMeasurement;
  final int tenure;

  PlotModel({
    required this.plotId,
    required this.lat,
    required this.long,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
  });

  factory PlotModel.fromJson(Map<String, dynamic> json) => PlotModel(
    plotId: json["plotId"] ?? 0,
    lat: json["lat"] ?? 0.0,
    long: json["long"] ?? 0.0,
    name: json["name"] ?? "",
    plantingArea: json["plantingArea"] ?? 0.0,
    unitOfMeasurement: json["unitOfMeasurement"] ?? 0,
    tenure: json["tenure"] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "plotId": plotId,
    "lat": lat,
    "long": long,
    "name": name,
    "plantingArea": plantingArea,
    "unitOfMeasurement": unitOfMeasurement,
    "tenure": tenure,
  };
}
