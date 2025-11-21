class UserCropSyncResponse {
  final bool success;
  final List<UserCropSyncItem> data;
  final int? errorCode;

  UserCropSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory UserCropSyncResponse.fromJson(Map<String, dynamic> json) {
    return UserCropSyncResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List?)
              ?.map((e) => UserCropSyncItem.fromJson(e))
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

class UserCropSyncItem {
  final int userId;
  final int cropId;
  final bool status;

  UserCropSyncItem({
    required this.userId,
    required this.cropId,
    required this.status,
  });

  factory UserCropSyncItem.fromJson(Map<String, dynamic> json) => UserCropSyncItem(
        userId: json['userId'] ?? 0,
        cropId: json['cropId'] ?? 0,
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'cropId': cropId,
        'status': status,
      };
}
