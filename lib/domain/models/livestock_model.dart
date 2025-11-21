class LivestockModel {
  final int livestockId;
  final String name;
  final String imageUrl;
  final String? code;
  final bool status;

  LivestockModel({
    required this.livestockId,
    required this.name,
    required this.imageUrl,
    this.code,
    required this.status,
  });

  factory LivestockModel.fromJson(Map<String, dynamic> json) {
    return LivestockModel(
      livestockId: json["livestockId"] ?? 0,
      name: json["name"] ?? "",
      imageUrl: json["imageUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "livestockId": livestockId,
      "name": name,
      "imageUrl": imageUrl,
      "code": code,
      "status": status,
    };
  }
}
