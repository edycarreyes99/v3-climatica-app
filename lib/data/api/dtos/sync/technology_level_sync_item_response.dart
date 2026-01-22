class TechnologyLevelSyncItemResponse {
  final int technologyLevelId;
  final String name;
  final bool status;

  TechnologyLevelSyncItemResponse({
    required this.technologyLevelId,
    required this.name,
    required this.status,
  });

  factory TechnologyLevelSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      TechnologyLevelSyncItemResponse(
        technologyLevelId: json['technologyLevelId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'technologyLevelId': technologyLevelId,
    'name': name,
    'status': status,
  };
}
