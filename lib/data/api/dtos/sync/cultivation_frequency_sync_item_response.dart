class CultivationFrequencySyncItemResponse {
  final int cultivationFrequencyId;
  final String name;
  final String? description;
  final bool status;

  CultivationFrequencySyncItemResponse({
    required this.cultivationFrequencyId,
    required this.name,
    this.description,
    required this.status,
  });

  factory CultivationFrequencySyncItemResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return CultivationFrequencySyncItemResponse(
      cultivationFrequencyId: json["cultivationFrequencyId"] ?? 0,
      name: json["name"] ?? "",
      description: json["description"],
      status: json["status"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "cultivationFrequencyId": cultivationFrequencyId,
      "name": name,
      "description": description,
      "status": status,
    };
  }
}
