class MapClassificationModel {
  final int mapClassificationId;
  final int mapTypeId;
  final String name;
  final String description;
  final int homologation;
  final bool status;

  MapClassificationModel({
    required this.mapClassificationId,
    required this.mapTypeId,
    required this.name,
    required this.description,
    required this.homologation,
    required this.status,
  });

  factory MapClassificationModel.fromJson(Map<String, dynamic> json) =>
      MapClassificationModel(
        mapClassificationId: json["mapClassificationId"] ?? 0,
        mapTypeId: json["mapTypeId"] ?? 0,
        name: json["name"] ?? "",
        description: json["description"] ?? "",
        homologation: json["homologation"] ?? 0,
        status: json["status"] ?? true,
      );

  Map<String, dynamic> toJson() => {
        "mapClassificationId": mapClassificationId,
        "mapTypeId": mapTypeId,
        "name": name,
        "description": description,
        "homologation": homologation,
        "status": status,
      };
}
