class StageSyncItemResponse {
  final int stageId;
  final String name;
  final bool status;

  StageSyncItemResponse({
    required this.stageId,
    required this.name,
    required this.status,
  });

  factory StageSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      StageSyncItemResponse(
        stageId: json['stageId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'stageId': stageId,
        'name': name,
        'status': status,
      };
}
