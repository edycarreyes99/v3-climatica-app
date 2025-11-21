class CropModel {
  final int cropId;
  final String name;
  final String imageUrl;
  final String? code;
  final bool status;

  CropModel({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    this.code,
    required this.status,
  });

  factory CropModel.fromJson(Map<String, dynamic> json) {
    return CropModel(
      cropId: json["cropId"] ?? 0,
      name: json["name"] ?? "",
      imageUrl: json["imageUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "cropId": cropId,
      "name": name,
      "imageUrl": imageUrl,
      "code": code,
      "status": status,
    };
  }
}
