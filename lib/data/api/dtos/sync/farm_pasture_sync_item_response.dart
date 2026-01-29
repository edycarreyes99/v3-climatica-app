class FarmPastureSyncItemResponse {
  final int farmId;
  final int pastureId;

  FarmPastureSyncItemResponse({
    required this.farmId,
    required this.pastureId,
  });

  factory FarmPastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      FarmPastureSyncItemResponse(
        farmId: json['farmId'] ?? 0,
        pastureId: json['pastureId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'farmId': farmId,
    'pastureId': pastureId,
  };
}
