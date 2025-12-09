import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';

class MeasurementUnitDataResponse {
  final List<MeasurementUnitItemResponse> measurementUnits;
  final List<TranslationItemResponse> translations;

  MeasurementUnitDataResponse({
    required this.measurementUnits,
    required this.translations,
  });

  factory MeasurementUnitDataResponse.fromJson(Map<String, dynamic> json) {
    return MeasurementUnitDataResponse(
      measurementUnits: (json['measurementUnits'] as List? ?? [])
          .map((e) => MeasurementUnitItemResponse.fromJson(e))
          .toList(),
      translations: (json['translations'] as List? ?? [])
          .map((e) => TranslationItemResponse.fromJson(e))
          .toList(),
    );
  }
}

class MeasurementUnitItemResponse {
  int measurementUnitId;
  String name;
  String description;
  String abbreviation;
  bool? area;
  bool? weight;
  bool? weather;

  MeasurementUnitItemResponse({
    required this.measurementUnitId,
    required this.name,
    required this.description,
    required this.abbreviation,
    this.area,
    this.weight,
    this.weather,
  });

  factory MeasurementUnitItemResponse.fromJson(Map<String, dynamic> json) {
    return MeasurementUnitItemResponse(
      measurementUnitId: json['measurementUnitId'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
      abbreviation: json['abbreviation'] ?? "",
      area: json['area'] ?? false,
      weight: json['weight'] ?? false,
      weather: json['weather'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'measurementUnitId': measurementUnitId,
    'name': name,
    'description': description,
    'abbreviation': abbreviation,
    'area': area,
    'weight': weight,
    'weather': weather,
  };
}
