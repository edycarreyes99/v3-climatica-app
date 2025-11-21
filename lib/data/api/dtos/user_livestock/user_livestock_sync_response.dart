class UserLivestockSyncResponse {
  final bool success;
  final List<UserLivestockSyncItem> data;
  final int? errorCode;

  UserLivestockSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory UserLivestockSyncResponse.fromJson(Map<String, dynamic> json) {
    return UserLivestockSyncResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List?)
              ?.map((e) => UserLivestockSyncItem.fromJson(e))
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

class UserLivestockSyncItem {
  final int userId;
  final int livestockId;
  final bool status;

  UserLivestockSyncItem({
    required this.userId,
    required this.livestockId,
    required this.status,
  });

  factory UserLivestockSyncItem.fromJson(Map<String, dynamic> json) => UserLivestockSyncItem(
        userId: json['userId'] ?? 0,
        livestockId: json['livestockId'] ?? 0,
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'livestockId': livestockId,
        'status': status,
      };
}
