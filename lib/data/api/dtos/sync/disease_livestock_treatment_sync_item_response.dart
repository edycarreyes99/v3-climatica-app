class DiseaseLivestockTreatmentSyncItemResponse {
  final int diseaseLivestockTreatmentId;
  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockTreatmentSyncItemResponse({
    required this.diseaseLivestockTreatmentId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });

  factory DiseaseLivestockTreatmentSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockTreatmentSyncItemResponse(
      diseaseLivestockTreatmentId: json['diseaseLivestockTreatmentId'] ?? 0,
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockTreatmentId': diseaseLivestockTreatmentId,
      'diseaseLivestockId': diseaseLivestockId,
      'description': description,
      'position': position,
    };
  }
}
