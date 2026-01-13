class UserDiseaseLivestockFavoriteSyncItemResponse {
  final int userId;
  final int diseaseLivestockId;

  UserDiseaseLivestockFavoriteSyncItemResponse({
    required this.userId,
    required this.diseaseLivestockId,
  });

  factory UserDiseaseLivestockFavoriteSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserDiseaseLivestockFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'diseaseLivestockId': diseaseLivestockId};
}
