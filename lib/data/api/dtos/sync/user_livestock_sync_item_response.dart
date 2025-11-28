class UserLivestockSyncItemResponse {
  final int userId;
  final int livestockId;
  final bool status;

  UserLivestockSyncItemResponse({
    required this.userId,
    required this.livestockId,
    required this.status,
  });

  factory UserLivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserLivestockSyncItemResponse(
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
