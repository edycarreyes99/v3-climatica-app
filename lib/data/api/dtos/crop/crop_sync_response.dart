class CropSyncResponse {
  final bool success;
  final CropSyncDataResponse? data;
  final int? errorCode;

  CropSyncResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory CropSyncResponse.fromJson(Map<String, dynamic> json) =>
      CropSyncResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? CropSyncDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.toJson(),
        'errorCode': errorCode,
      };
}

class CropSyncDataResponse {
  final List<CropSyncItemResponse> cropList;

  CropSyncDataResponse({
    required this.cropList,
  });

  factory CropSyncDataResponse.fromJson(Map<String, dynamic> json) =>
      CropSyncDataResponse(
        cropList: (json['cropList'] as List?)
                ?.map((e) => CropSyncItemResponse.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'cropList': cropList.map((e) => e.toJson()).toList(),
      };
}

class CropSyncItemResponse {
  final int cropId;
  final String name;
  final String imageUrl;
  final bool status;

  CropSyncItemResponse({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory CropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropSyncItemResponse(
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
