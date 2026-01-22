class DiseaseLivestockFileSyncItemResponse {
  final int diseaseLivestockId;
  final int fileId;
  final String imageUrl;

  DiseaseLivestockFileSyncItemResponse({
    required this.diseaseLivestockId,
    required this.fileId,
    required this.imageUrl,
  });

  factory DiseaseLivestockFileSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseLivestockFileSyncItemResponse(
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      fileId: json['fileId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'diseaseLivestockId': diseaseLivestockId, 'fileId': fileId, 'imageUrl': imageUrl};
  }
}
