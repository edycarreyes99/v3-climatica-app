class PastureClassificationModel {
  final int pastureClassificationId;
  final String name;
  final bool status;

  PastureClassificationModel({
    required this.pastureClassificationId,
    required this.name,
    required this.status,
  });

  factory PastureClassificationModel.fromJson(Map<String, dynamic> json) {
    return PastureClassificationModel(
      pastureClassificationId: json["pastureClassificationId"] ?? 0,
      name: json["name"] ?? "",
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureClassificationId": pastureClassificationId,
      "name": name,
      "status": status,
    };
  }
}
