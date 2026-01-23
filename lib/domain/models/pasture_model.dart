class PastureModel {
  final int pastureId;
  final String name;
  final String iconUrl;
  final String? code;
  final bool status;
  final String? thumbnail;

  PastureModel({
    required this.pastureId,
    required this.name,
    required this.iconUrl,
    this.code,
    required this.status,
    this.thumbnail
  });

  factory PastureModel.fromJson(Map<String, dynamic> json) {
    return PastureModel(
      pastureId: json["pastureId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
      thumbnail: json["thumbnail"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureId": pastureId,
      "name": name,
      "iconUrl": iconUrl,
      "code": code,
      "status": status,
      "thumbnail": thumbnail,
    };
  }
}
