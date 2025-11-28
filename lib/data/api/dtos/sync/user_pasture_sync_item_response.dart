class UserPastureSyncItemResponse {
  final int userId;
  final int pastureId;
  final bool status;

  UserPastureSyncItemResponse({
    required this.userId,
    required this.pastureId,
    required this.status,
  });

  factory UserPastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserPastureSyncItemResponse(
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
