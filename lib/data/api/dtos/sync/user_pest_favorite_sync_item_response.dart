class UserPestFavoriteSyncItemResponse {
  final int userId;
  final int pestId;

  UserPestFavoriteSyncItemResponse({required this.userId, required this.pestId});

  factory UserPestFavoriteSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserPestFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        pestId: json['pestId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'pestId': pestId};
}
