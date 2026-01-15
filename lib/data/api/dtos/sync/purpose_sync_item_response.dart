class PurposeSyncItemResponse {
  final int purposeId;
  final String name;
  final bool status;

  PurposeSyncItemResponse({required this.purposeId, required this.name, required this.status});

  factory PurposeSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return PurposeSyncItemResponse(
      purposeId: json['purposeId'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'purposeId': purposeId, 'name': name, 'status': status};
  }
}
