class LivestockModel {
  final int livestockId;
  final String name;
  final String iconUrl;
  final String? code;
  final bool status;

  LivestockModel({
    required this.livestockId,
    required this.name,
    required this.iconUrl,
    this.code,
    required this.status,
  });

  factory LivestockModel.fromJson(Map<String, dynamic> json) {
    return LivestockModel(
      livestockId: json["livestockId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "livestockId": livestockId,
      "name": name,
      "iconUrl": iconUrl,
      "code": code,
      "status": status,
    };
  }
}
