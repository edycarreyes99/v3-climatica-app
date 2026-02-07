class PastureClassificationSyncItemResponse {
  final int pastureClassificationId;
  final String name;
  final bool status;

  PastureClassificationSyncItemResponse({
    required this.pastureClassificationId,
    required this.name,
    required this.status,
  });

  factory PastureClassificationSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureClassificationSyncItemResponse(
        pastureClassificationId: json['pastureClassificationId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'pastureClassificationId': pastureClassificationId,
    'name': name,
    'status': status,
  };
}
