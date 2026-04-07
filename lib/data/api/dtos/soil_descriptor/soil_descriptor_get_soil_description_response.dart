class SoilDescriptorGetSoilDescriptionResponse {
  final List<SoilDescriptorResult>? data;
  final String? message;

  SoilDescriptorGetSoilDescriptionResponse({
    this.data,
    this.message,
  });

  factory SoilDescriptorGetSoilDescriptionResponse.fromJson(Map<String, dynamic> json) {
    return SoilDescriptorGetSoilDescriptionResponse(
      data: (json['data'] as List?)
          ?.map((e) => SoilDescriptorResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );
  }
}

class SoilDescriptorResult {
  final int mapTypeId;
  final int classificationMapId;
  final int value;

  SoilDescriptorResult({
    required this.mapTypeId,
    required this.classificationMapId,
    required this.value,
  });

  factory SoilDescriptorResult.fromJson(Map<String, dynamic> json) {
    return SoilDescriptorResult(
      mapTypeId: json['mapTypeId'] as int,
      classificationMapId: json['classificationMapId'] as int,
      value: json['value'] as int,
    );
  }
}
