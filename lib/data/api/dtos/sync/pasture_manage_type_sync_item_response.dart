class PastureManageTypeSyncItemResponse {
  final int pastureTypeManageId;
  final String name;
  final bool status;

  PastureManageTypeSyncItemResponse({
    required this.pastureTypeManageId,
    required this.name,
    required this.status,
  });

  factory PastureManageTypeSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureManageTypeSyncItemResponse(
        pastureTypeManageId: json['pastureTypeManageId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'pastureTypeManageId': pastureTypeManageId,
    'name': name,
    'status': status,
  };
}
