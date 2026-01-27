class DiseaseLivestockSyncItemResponse {
  final int diseaseLivestockId;
  final int diseaseLivestockClassificationId;
  final String name;
  final String causalAgent;
  final bool status;
  final String? thumbnail;

  DiseaseLivestockSyncItemResponse({
    required this.diseaseLivestockId,
    required this.diseaseLivestockClassificationId,
    required this.name,
    required this.causalAgent,
    required this.status,
    this.thumbnail
  });

  factory DiseaseLivestockSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockSyncItemResponse(
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      diseaseLivestockClassificationId: json['diseaseLivestockClassificationId'] ?? 0,
      name: json['name'] ?? '',
      causalAgent: json['causalAgent'] ?? '',
      status: json['status'] ?? false,
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseLivestockId': diseaseLivestockId,
      'diseaseLivestockClassificationId': diseaseLivestockClassificationId,
      'name': name,
      'causalAgent': causalAgent,
      'status': status,
      'thumbnail': thumbnail
    };
  }
}
