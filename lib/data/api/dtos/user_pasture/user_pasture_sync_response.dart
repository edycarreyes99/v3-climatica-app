class UserPastureSyncResponse {
  final bool success;
  final List<UserPastureSyncItem> data;
  final int? errorCode;

  UserPastureSyncResponse({
    required this.success,
    required this.data,
    this.errorCode,
  });

  factory UserPastureSyncResponse.fromJson(Map<String, dynamic> json) {
    return UserPastureSyncResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List?)
              ?.map((e) => UserPastureSyncItem.fromJson(e))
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

class UserPastureSyncItem {
  final int userId;
  final int pastureId;
  final bool status;

  UserPastureSyncItem({
    required this.userId,
    required this.pastureId,
    required this.status,
  });

  factory UserPastureSyncItem.fromJson(Map<String, dynamic> json) => UserPastureSyncItem(
        userId: json['userId'] ?? 0,
        pastureId: json['pastureId'] ?? 0,
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'pastureId': pastureId,
        'status': status,
      };
}
