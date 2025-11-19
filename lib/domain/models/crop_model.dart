class CropModel {
  final int cropId;
  final String name;
  final String imageUrl;
  final String? code;

  CropModel({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    this.code,
  });

  /// Factory para crear desde JSON
  factory CropModel.fromJson(Map<String, dynamic> json) {
    return CropModel(
      cropId: json["CropID"] ?? 0,
      name: json["name"] ?? "",
      imageUrl: json["image"] ?? "",
      code: json["code"],
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      "CropId": cropId,
      "name": name,
      "imageUrl": imageUrl,
      "code": code,
    };
  }
}
