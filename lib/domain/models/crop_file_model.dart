class CropFileModel {
  final int cropId;
  final int fileId;
  final String imageUrl;

  CropFileModel({
    required this.cropId,
    required this.fileId,
    required this.imageUrl,
  });

  factory CropFileModel.fromJson(Map<String, dynamic> json) => CropFileModel(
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
