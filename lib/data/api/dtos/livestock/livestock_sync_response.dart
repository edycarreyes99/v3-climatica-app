class LivestockSyncResponse {
  final bool success;
  final LivestockSyncDataResponse? data;
  final int? errorCode;

  LivestockSyncResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory LivestockSyncResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? LivestockSyncDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.toJson(),
        'errorCode': errorCode,
      };
}

class LivestockSyncDataResponse {
  final List<LivestockSyncItemResponse> livestockList;

  LivestockSyncDataResponse({
    required this.livestockList,
  });

  factory LivestockSyncDataResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncDataResponse(
        livestockList: (json['livestockList'] as List?)
                ?.map((e) => LivestockSyncItemResponse.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'livestockList': livestockList.map((e) => e.toJson()).toList(),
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
