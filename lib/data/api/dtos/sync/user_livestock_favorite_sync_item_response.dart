class UserLivestockFavoriteSyncItemResponse {
  final int userId;
  final int livestockId;

  UserLivestockFavoriteSyncItemResponse({required this.userId, required this.livestockId});

  factory UserLivestockFavoriteSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserLivestockFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        livestockId: json['livestockId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'livestockId': livestockId};
}
