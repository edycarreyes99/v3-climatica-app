class ManagementTypeSyncItemResponse {
  final int managementTypeId;
  final String name;
  final bool status;

  ManagementTypeSyncItemResponse({
    required this.managementTypeId,
    required this.name,
    required this.status,
  });

  factory ManagementTypeSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      ManagementTypeSyncItemResponse(
        managementTypeId: json['managementTypeId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {'managementTypeId': managementTypeId, 'name': name, 'status': status};
}
