class FarmCropSyncItemResponse {
  final int farmId;
  final int cropId;

  FarmCropSyncItemResponse({required this.farmId, required this.cropId});

  factory FarmCropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      FarmCropSyncItemResponse(
        farmId: json['farmId'] ?? 0,
        cropId: json['cropId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'farmId': farmId, 'cropId': cropId};
}
