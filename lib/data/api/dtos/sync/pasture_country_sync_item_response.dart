class PastureCountrySyncItemResponse {
  final int pastureId;
  final int countryId;
  final String name;

  PastureCountrySyncItemResponse({
    required this.pastureId,
    required this.countryId,
    required this.name,
  });

  factory PastureCountrySyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureCountrySyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        countryId: json['countryId'] ?? 0,
        name: json['name'] ?? '',
      );

  Map<String, dynamic> toJson() => {
    'pastureId': pastureId,
    'countryId': countryId,
    'name': name,
  };
}
