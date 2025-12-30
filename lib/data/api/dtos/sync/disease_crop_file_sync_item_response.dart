class DiseaseCropFileSyncItemResponse {
  final int diseaseCropId;
  final int fileId;
  final String imageUrl;

  DiseaseCropFileSyncItemResponse({
    required this.diseaseCropId,
    required this.fileId,
    required this.imageUrl,
  });

  factory DiseaseCropFileSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseCropFileSyncItemResponse(
      diseaseCropId: json['diseaseCropId'] ?? 0,
      fileId: json['fileId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseCropId': diseaseCropId,
      'fileId': fileId,
      'imageUrl': imageUrl,
    };
  }
}
