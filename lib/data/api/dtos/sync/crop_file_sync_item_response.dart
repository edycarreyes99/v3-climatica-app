class CropFileSyncItemResponse {
  final int cropId;
  final int fileId;
  final String imageUrl;

  CropFileSyncItemResponse({
    required this.cropId,
    required this.fileId,
    required this.imageUrl,
  });

  factory CropFileSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropFileSyncItemResponse(
        cropId: json['cropId'] ?? 0,
        fileId: json['fileId'] ?? 0,
        imageUrl: json['imageUrl'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'cropId': cropId,
        'fileId': fileId,
        'imageUrl': imageUrl,
      };
}
