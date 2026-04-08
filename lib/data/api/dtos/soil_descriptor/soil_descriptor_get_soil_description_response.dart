class SoilDescriptorGetSoilDescriptionResponse {
  final bool success;
  final List<SoilDescriptorResult>? data;
  final int? errorCode;

  SoilDescriptorGetSoilDescriptionResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory SoilDescriptorGetSoilDescriptionResponse.fromJson(Map<String, dynamic> json) {
    return SoilDescriptorGetSoilDescriptionResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List?)
          ?.map((e) => SoilDescriptorResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      errorCode: json['errorCode'] as int?,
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
