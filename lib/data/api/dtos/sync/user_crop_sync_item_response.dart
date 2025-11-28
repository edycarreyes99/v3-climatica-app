class UserCropSyncItemResponse {
  final int userId;
  final int cropId;
  final bool status;

  UserCropSyncItemResponse({
    required this.userId,
    required this.cropId,
    required this.status,
  });

  factory UserCropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserCropSyncItemResponse(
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
