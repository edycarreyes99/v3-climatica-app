class DiseaseLivestockSymptomSyncItemResponse {
  final int diseaseLivestockSymptomId;
  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockSymptomSyncItemResponse({
    required this.diseaseLivestockSymptomId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });

  factory DiseaseLivestockSymptomSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockSymptomSyncItemResponse(
      diseaseLivestockSymptomId: json['diseaseLivestockSymptomId'] ?? 0,
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockSymptomId': diseaseLivestockSymptomId,
      'diseaseLivestockId': diseaseLivestockId,
      'description': description,
      'position': position,
    };
  }
}
