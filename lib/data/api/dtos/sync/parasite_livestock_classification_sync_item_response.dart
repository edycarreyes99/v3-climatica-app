class ParasiteLivestockClassificationSyncItemResponse {
  final int parasiteLivestockClassificationId;
  final String name;
  final bool status;

  ParasiteLivestockClassificationSyncItemResponse({
    required this.parasiteLivestockClassificationId,
    required this.name,
    required this.status,
  });

  factory ParasiteLivestockClassificationSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteLivestockClassificationSyncItemResponse(
      parasiteLivestockClassificationId: json['parasiteLivestockClassificationId'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parasiteLivestockClassificationId': parasiteLivestockClassificationId,
      'name': name,
      'status': status,
    };
  }
}
