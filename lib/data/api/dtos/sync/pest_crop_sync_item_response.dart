class PestCropSyncItemResponse {
  final int pestId;
  final int cropId;

  PestCropSyncItemResponse({required this.pestId, required this.cropId});

  factory PestCropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PestCropSyncItemResponse(
        pestId: json['pestId'] ?? 0,
        cropId: json['cropId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'pestId': pestId, 'cropId': cropId};
}
