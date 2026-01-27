class LivestockModel {
  final int livestockId;
  final String name;
  final String? iconUrl;
  final String? code;
  final bool status;
  final int purposeId;
  final String climateDescription;
  final String? thumbnail;

  LivestockModel({
    required this.livestockId,
    required this.name,
    required this.iconUrl,
    required this.code,
    required this.status,
    required this.purposeId,
    required this.climateDescription,
    this.thumbnail,
  });

  factory LivestockModel.fromJson(Map<String, dynamic> json) {
    return LivestockModel(
      livestockId: json["livestockId"] ?? 0,
      name: json["name"] ?? "",
      iconUrl: json["iconUrl"] ?? "",
      code: json["code"],
      status: json["status"] ?? false,
      purposeId: json["purposeId"] ?? 0,
      climateDescription: json["climateDescription"] ?? "",
      thumbnail: json["thumbnail"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "livestockId": livestockId,
      "name": name,
      "iconUrl": iconUrl,
      "code": code,
      "status": status,
      "purposeId": purposeId,
      "climateDescription": climateDescription,
    };
  }
}
