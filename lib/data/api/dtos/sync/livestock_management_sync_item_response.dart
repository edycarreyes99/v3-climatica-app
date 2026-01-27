class LivestockManagementSyncItemResponse {
  final int livestockManagementId;
  final int livestockId;
  final int technologyLevelId;
  final int managementTypeId;
  final int position;
  final String description;

  LivestockManagementSyncItemResponse({
    required this.livestockManagementId,
    required this.livestockId,
    required this.technologyLevelId,
    required this.managementTypeId,
    required this.position,
    required this.description,
  });

  factory LivestockManagementSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockManagementSyncItemResponse(
        livestockManagementId: json['livestockManagementId'] ?? 0,
        livestockId: json['livestockId'] ?? 0,
        technologyLevelId: json['technologyLevelId'] ?? 0,
        managementTypeId: json['managementTypeId'] ?? 0,
        position: json['position'] ?? 0,
        description: json['description'] ?? '',
      );

  Map<String, dynamic> toJson() => {
    'livestockManagementId': livestockManagementId,
    'livestockId': livestockId,
    'technologyLevelId': technologyLevelId,
    'managementTypeId': managementTypeId,
    'position': position,
    'description': description,
  };
}
