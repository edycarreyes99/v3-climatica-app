class ServiceModel {
  final int serviceId;
  final String name;
  final String nameKey;
  final bool status;

  ServiceModel({
    required this.serviceId,
    required this.name,
    required this.nameKey,
    required this.status,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      serviceId: json["serviceId"] ?? 0,
      name: json["name"] ?? "",
      nameKey: json["nameKey"] ?? "",
      status: json["status"] ?? false,
    );
  }
}