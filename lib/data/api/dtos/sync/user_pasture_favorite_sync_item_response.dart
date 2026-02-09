class UserPastureFavoriteSyncItemResponse {
  final int userId;
  final int pastureId;

  UserPastureFavoriteSyncItemResponse({
    required this.userId,
    required this.pastureId,
  });

  factory UserPastureFavoriteSyncItemResponse.fromJson(
    Map<String, dynamic> json,
  ) => UserPastureFavoriteSyncItemResponse(
    userId: json['userId'] ?? 0,
    pastureId: json['pastureId'] ?? 0,
  );

  Map<String, dynamic> toJson() => {'userId': userId, 'pastureId': pastureId};
}
