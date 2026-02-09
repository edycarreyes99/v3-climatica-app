class PastureUseModel {
  final int pastureUseId;
  final String name;
  final bool status;

  PastureUseModel({
    required this.pastureUseId,
    required this.name,
    required this.status,
  });

  factory PastureUseModel.fromJson(Map<String, dynamic> json) {
    return PastureUseModel(
      pastureUseId: json["pastureUseId"] ?? 0,
      name: json["name"] ?? "",
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureUseId": pastureUseId,
      "name": name,
      "status": status,
    };
  }
}
