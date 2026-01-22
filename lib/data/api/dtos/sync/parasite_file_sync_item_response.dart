class ParasiteFileSyncItemResponse {
  final int fileId;
  final int parasiteId;
  final String imageUrl;

  ParasiteFileSyncItemResponse({
    required this.fileId,
    required this.parasiteId,
    required this.imageUrl,
  });

  factory ParasiteFileSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteFileSyncItemResponse(
      fileId: json['fileId'] ?? 0,
      parasiteId: json['parasiteId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'fileId': fileId, 'parasiteId': parasiteId, 'imageUrl': imageUrl};
  }
}
