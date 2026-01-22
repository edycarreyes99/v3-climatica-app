class UserParasiteLivestockFavoriteSyncItemResponse {
  final int userId;
  final int parasiteLivestockId;

  UserParasiteLivestockFavoriteSyncItemResponse({
    required this.userId,
    required this.parasiteLivestockId,
  });

  factory UserParasiteLivestockFavoriteSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserParasiteLivestockFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        parasiteLivestockId: json['parasiteLivestockId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'parasiteLivestockId': parasiteLivestockId};
}
