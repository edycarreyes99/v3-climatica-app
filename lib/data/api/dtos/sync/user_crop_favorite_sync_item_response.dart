class UserCropFavoriteSyncItemResponse {
  final int userId;
  final int cropId;

  UserCropFavoriteSyncItemResponse({
    required this.userId,
    required this.cropId,
  });

  factory UserCropFavoriteSyncItemResponse.fromJson(
    Map<String, dynamic> json,
  ) =>
      UserCropFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        cropId: json['cropId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'cropId': cropId,
      };
}
