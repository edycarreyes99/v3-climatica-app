import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';

class LandTenureDataResponse {
  final List<LandTenureItemResponse> landTenures;
  final List<TranslationItemResponse> translations;

  LandTenureDataResponse({
    required this.landTenures,
    required this.translations,
  });

  factory LandTenureDataResponse.fromJson(Map<String, dynamic> json) {
    return LandTenureDataResponse(
      landTenures: (json['landTenures'] as List? ?? [])
          .map((e) => LandTenureItemResponse.fromJson(e))
          .toList(),
      translations: (json['translations'] as List? ?? [])
          .map((e) => TranslationItemResponse.fromJson(e))
          .toList(),
    );
  }
}

class LandTenureItemResponse {
  final int landTenureId;
  final String name;
  final String description;

  LandTenureItemResponse({
    required this.landTenureId,
    required this.name,
    required this.description,
  });

  factory LandTenureItemResponse.fromJson(Map<String, dynamic> json) {
    return LandTenureItemResponse(
      landTenureId: json['landTenureId'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    'landTenureId': landTenureId,
    'name': name,
    'description': description,
  };
}
