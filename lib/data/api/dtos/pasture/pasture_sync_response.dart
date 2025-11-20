class PastureSyncResponse {
  final bool success;
  final List<PastureSyncItemResponse> data;
  final int? errorCode;

  PastureSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory PastureSyncResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncResponse(
        success: json['success'] ?? false,
        data: (json['data'] as List?)
                ?.map((e) => PastureSyncItemResponse.fromJson(e))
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

class PastureSyncItemResponse {
  final int pastureId;
  final String name;
  final String imageUrl;
  final bool status;

  PastureSyncItemResponse({
    required this.pastureId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory PastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'pastureId': pastureId,
        'name': name,
        'imageUrl': imageUrl,
        'status': status,
      };
}
