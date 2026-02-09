class PastureFileSyncItemResponse {
  final int pastureId;
  final int fileId;
  final String imageUrl;

  PastureFileSyncItemResponse({
    required this.pastureId,
    required this.fileId,
    required this.imageUrl,
  });

  factory PastureFileSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureFileSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        fileId: json['fileId'] ?? 0,
        imageUrl: json['imageUrl'] ?? '',
      );

  Map<String, dynamic> toJson() => {
    'pastureId': pastureId,
    'fileId': fileId,
    'imageUrl': imageUrl,
  };
}
