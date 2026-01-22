class LivestockFileSyncItemResponse {
  final int livestockId;
  final int fileId;
  final String imageUrl;

  LivestockFileSyncItemResponse({
    required this.livestockId,
    required this.fileId,
    required this.imageUrl,
  });

  factory LivestockFileSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockFileSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        fileId: json['fileId'] ?? 0,
        imageUrl: json['imageUrl'] ?? '',
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'fileId': fileId,
    'imageUrl': imageUrl,
  };
}
