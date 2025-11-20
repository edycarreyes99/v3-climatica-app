class LivestockSyncResponse {
  final bool success;
  final List<LivestockSyncItemResponse> data;
  final int? errorCode;

  LivestockSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory LivestockSyncResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncResponse(
        success: json['success'] ?? false,
        data: (json['data'] as List?)
                ?.map((e) => LivestockSyncItemResponse.fromJson(e))
                .toList() ??
            [],
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data.map((e) => e.toJson()).toList(),
        'errorCode': errorCode,
      };
}

class LivestockSyncItemResponse {
  final int livestockId;
  final String name;
  final String imageUrl;
  final bool status;

  LivestockSyncItemResponse({
    required this.livestockId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory LivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'livestockId': livestockId,
        'name': name,
        'imageUrl': imageUrl,
        'status': status,
      };
}
