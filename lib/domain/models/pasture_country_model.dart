class PastureCountryModel {
  final int pastureId;
  final int countryId;
  final String name;

  PastureCountryModel({
    required this.pastureId,
    required this.countryId,
    required this.name,
  });

  factory PastureCountryModel.fromJson(Map<String, dynamic> json) {
    return PastureCountryModel(
      pastureId: json["pastureId"] ?? 0,
      countryId: json["countryId"] ?? 0,
      name: json["name"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureId": pastureId,
      "countryId": countryId,
      "name": name,
    };
  }
}
