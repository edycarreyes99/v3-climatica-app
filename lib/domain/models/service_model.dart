class CountryServiceModel {
  final int serviceId;
  final String name;
  final String nameKey;

  CountryServiceModel({
    required this.serviceId,
    required this.name,
    required this.nameKey,
  });

  factory CountryServiceModel.fromJson(Map<String, dynamic> json) {
    return CountryServiceModel(
      serviceId: json["serviceId"] ?? 0,
      name: json["name"] ?? "",
      nameKey: json["nameKey"] ?? "",
    );
  }
}
