class CropModel {
  final int cropId;
  final String name;
  final String iconUrl;
  final String? code;
  final bool status;

  CropModel({
    required this.cropId,
    required this.name,
    required this.iconUrl,
    this.code,
    required this.status,
  });

  factory CropModel.fromJson(Map<String, dynamic> json) {
    return CropModel(
      cropId: json["cropId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "cropId": cropId,
      "name": name,
      "iconUrl": iconUrl,
      "code": code,
      "status": status,
    };
  }
}
