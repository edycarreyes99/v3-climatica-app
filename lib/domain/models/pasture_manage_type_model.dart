class PastureManageTypeModel {
  final int pastureTypeManageId;
  final String name;
  final bool status;

  PastureManageTypeModel({
    required this.pastureTypeManageId,
    required this.name,
    required this.status,
  });

  factory PastureManageTypeModel.fromJson(Map<String, dynamic> json) {
    return PastureManageTypeModel(
      pastureTypeManageId: json["pastureTypeManageId"] ?? 0,
      name: json["name"] ?? "",
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureTypeManageId": pastureTypeManageId,
      "name": name,
      "status": status,
    };
  }
}
