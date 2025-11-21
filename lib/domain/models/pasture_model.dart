class PastureModel {
  final int pastureId;
  final String name;
  final String imageUrl;
  final String? code;
  final bool status;

  PastureModel({
    required this.pastureId,
    required this.name,
    required this.imageUrl,
    this.code,
    required this.status,
  });

  factory PastureModel.fromJson(Map<String, dynamic> json) {
    return PastureModel(
      pastureId: json["pastureId"] ?? 0,
      name: json["name"] ?? "",
      imageUrl: json["imageUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureId": pastureId,
      "name": name,
      "imageUrl": imageUrl,
      "code": code,
      "status": status,
    };
  }
}
