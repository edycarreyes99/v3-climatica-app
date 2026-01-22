class DiseaseLivestockTransmissionSyncItemResponse {
  final int diseaseLivestockTransmissionId;
  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockTransmissionSyncItemResponse({
    required this.diseaseLivestockTransmissionId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });

  factory DiseaseLivestockTransmissionSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockTransmissionSyncItemResponse(
      diseaseLivestockTransmissionId: json['diseaseLivestockTransmissionId'] ?? 0,
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockTransmissionId': diseaseLivestockTransmissionId,
      'diseaseLivestockId': diseaseLivestockId,
      'description': description,
      'position': position,
    };
  }
}
