class CropDiseaseCropSyncItemResponse {
  final int cropId;
  final int diseaseCropId;

  CropDiseaseCropSyncItemResponse({required this.cropId, required this.diseaseCropId});

  factory CropDiseaseCropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropDiseaseCropSyncItemResponse(
        cropId: json['cropId'] ?? 0,
        diseaseCropId: json['diseaseCropId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'cropId': cropId, 'diseaseCropId': diseaseCropId};
}
