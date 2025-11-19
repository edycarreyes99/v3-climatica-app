class PastureSyncResponse {
  final bool success;
  final PastureSyncDataResponse? data;
  final int? errorCode;

  PastureSyncResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory PastureSyncResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? PastureSyncDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.toJson(),
        'errorCode': errorCode,
      };
}

class PastureSyncDataResponse {
  final List<PastureSyncItemResponse> pastureList;

  PastureSyncDataResponse({
    required this.pastureList,
  });

  factory PastureSyncDataResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncDataResponse(
        pastureList: (json['pastureList'] as List?)
                ?.map((e) => PastureSyncItemResponse.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'pastureList': pastureList.map((e) => e.toJson()).toList(),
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
