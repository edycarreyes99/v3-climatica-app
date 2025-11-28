class CropSyncItemResponse {
  final int cropId;
  final String name;
  final String imageUrl;
  final bool status;

  CropSyncItemResponse({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory CropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropSyncItemResponse(
        cropId: json['cropId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'name': name,
    'imageUrl': imageUrl,
    'status': status,
  };
}
