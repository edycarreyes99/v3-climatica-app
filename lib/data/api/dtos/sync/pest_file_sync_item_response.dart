class PestFileSyncItemResponse {
  final int pestId;
  final int fileId;
  final String imageUrl;

  PestFileSyncItemResponse({
    required this.pestId,
    required this.fileId,
    required this.imageUrl,
  });

  factory PestFileSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return PestFileSyncItemResponse(
      pestId: json['pestId'] ?? 0,
      fileId: json['fileId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pestId': pestId,
      'fileId': fileId,
      'imageUrl': imageUrl,
    };
  }
}
