class CropSyncResponse {
  final bool success;
  final List<CropSyncItem> data;
  final int? errorCode;

  CropSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory CropSyncResponse.fromJson(Map<String, dynamic> json) {
    return CropSyncResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List?)
              ?.map((e) => CropSyncItem.fromJson(e))
              .toList() ??
          [],
      errorCode: json['errorCode'],
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data.map((e) => e.toJson()).toList(),
        'errorCode': errorCode,
      };
}

class CropSyncItem {
  final int cropId;
  final String name;
  final String imageUrl;
  final bool status;

  CropSyncItem({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory CropSyncItem.fromJson(Map<String, dynamic> json) => CropSyncItem(
        cropId: json['cropId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'cropId': cropId,
        'name': name,
        'imageUrl': imageUrl,
        'status': status,
      };
}
