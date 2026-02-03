class FarmLivestockSyncItemResponse {
  final int farmId;
  final int livestockId;

  FarmLivestockSyncItemResponse({
    required this.farmId,
    required this.livestockId,
  });

  factory FarmLivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      FarmLivestockSyncItemResponse(
        farmId: json['farmId'] ?? 0,
        livestockId: json['livestockId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'farmId': farmId,
    'livestockId': livestockId,
  };
}
