class FarmCropSyncItemResponse {
  final int farmCropId;
  final int farmId;
  final int cropId;
  final int? cropVarietyId;

  FarmCropSyncItemResponse({
    required this.farmCropId,
    required this.farmId,
    required this.cropId,
    required this.cropVarietyId,
  });

  factory FarmCropSyncItemResponse.fromJson(Map<String, dynamic> json) => FarmCropSyncItemResponse(
    farmCropId: json['farmCropId'] ?? 0,
    farmId: json['farmId'] ?? 0,
    cropId: json['cropId'] ?? 0,
    cropVarietyId: json['cropVarietyId'],
  );

  Map<String, dynamic> toJson() => {
    'farmCropId': farmCropId,
    'farmId': farmId,
    'cropId': cropId,
    'cropVarietyId': cropVarietyId,
  };
}
