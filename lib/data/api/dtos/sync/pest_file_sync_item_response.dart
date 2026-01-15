class PestFileSyncItemResponse {
  final int pestFileId;
  final int fileId;
  final String imageUrl;

  PestFileSyncItemResponse({
    required this.pestFileId,
    required this.fileId,
    required this.imageUrl,
  });

  factory PestFileSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return PestFileSyncItemResponse(
      pestFileId: json['pestFileId'] ?? 0,
      fileId: json['fileId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pestFileId': pestFileId,
      'fileId': fileId,
      'imageUrl': imageUrl,
    };
  }
}
