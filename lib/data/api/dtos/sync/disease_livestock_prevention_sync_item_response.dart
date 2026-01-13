class DiseaseLivestockPreventionSyncItemResponse {
  final int diseaseLivestockPreventionId;
  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockPreventionSyncItemResponse({
    required this.diseaseLivestockPreventionId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });

  factory DiseaseLivestockPreventionSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockPreventionSyncItemResponse(
      diseaseLivestockPreventionId: json['diseaseLivestockPreventionId'] ?? 0,
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockPreventionId': diseaseLivestockPreventionId,
      'diseaseLivestockId': diseaseLivestockId,
      'description': description,
      'position': position,
    };
  }
}
