class PastureManageSyncItemResponse {
  final int pastureManageId;
  final int pastureId;
  final int pastureTypeManageId;
  final String description;
  final int position;

  PastureManageSyncItemResponse({
    required this.pastureManageId,
    required this.pastureId,
    required this.pastureTypeManageId,
    required this.description,
    required this.position,
  });

  factory PastureManageSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureManageSyncItemResponse(
        pastureManageId: json['pastureManageId'] ?? 0,
        pastureId: json['pastureId'] ?? 0,
        pastureTypeManageId: json['pastureTypeManageId'] ?? 0,
        description: json['description'] ?? '',
        position: json['position'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'pastureManageId': pastureManageId,
    'pastureId': pastureId,
    'pastureTypeManageId': pastureTypeManageId,
    'description': description,
    'position': position,
  };
}
