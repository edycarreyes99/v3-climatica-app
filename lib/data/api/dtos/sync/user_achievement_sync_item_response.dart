class UserAchievementSyncItemResponse {
  final int userId;
  final int achievementId;
  final DateTime earnedAt;

  UserAchievementSyncItemResponse({
    required this.userId,
    required this.achievementId,
    required this.earnedAt,
  });

  factory UserAchievementSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserAchievementSyncItemResponse(
        userId: json['userId'] ?? 0,
        achievementId: json['achievementId'] ?? 0,
        earnedAt: json['earnedAt'] != null
            ? DateTime.parse(json['earnedAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'achievementId': achievementId,
    'earnedAt': earnedAt.toIso8601String(),
  };
}
