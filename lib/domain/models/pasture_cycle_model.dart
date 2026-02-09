class PastureCycleModel {
  final int pastureCycleId;
  final String name;
  final bool status;

  PastureCycleModel({
    required this.pastureCycleId,
    required this.name,
    required this.status,
  });

  factory PastureCycleModel.fromJson(Map<String, dynamic> json) {
    return PastureCycleModel(
      pastureCycleId: json["pastureCycleId"] ?? 0,
      name: json["name"] ?? "",
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureCycleId": pastureCycleId,
      "name": name,
      "status": status,
    };
  }
}
