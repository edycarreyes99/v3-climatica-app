class DiseaseLivestockClassificationSyncItemResponse {
  final int diseaseLivestockClassificationId;
  final String name;
  final bool status;

  DiseaseLivestockClassificationSyncItemResponse({
    required this.diseaseLivestockClassificationId,
    required this.name,
    required this.status,
  });

  factory DiseaseLivestockClassificationSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockClassificationSyncItemResponse(
      diseaseLivestockClassificationId: json['diseaseLivestockClassificationId'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockClassificationId': diseaseLivestockClassificationId,
      'name': name,
      'status': status,
    };
  }
}
